/**
 * Melodix — YouTube Data API v3 search proxy.
 * API key lives ONLY in Edge Function secrets (YOUTUBE_API_KEY). Never in the Flutter client.
 *
 * Auth: verify_jwt=false at gateway; function validates project anon apikey.
 * Accepts logged-in users (JWT) and guests (anon key only).
 * Rate limit: ~30/min/user, ~10/min/IP for anon (in-memory per isolate; MVP).
 */
import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const RATE_LIMIT_AUTHED_MAX = 30;
const RATE_LIMIT_ANON_MAX = 10;
const RATE_LIMIT_WINDOW_MS = 60_000;
const MAX_QUERY_LEN = 100;
const DEFAULT_MAX_RESULTS = 15;

type RateEntry = { count: number; resetAt: number };
const rateLimitByKey = new Map<string, RateEntry>();

type YtSearchItem = {
  id?: { videoId?: string };
  snippet?: {
    title?: string;
    channelTitle?: string;
    thumbnails?: {
      medium?: { url?: string };
      default?: { url?: string };
    };
  };
};

function jsonResponse(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function checkRateLimit(bucketKey: string, max: number): boolean {
  const now = Date.now();
  const entry = rateLimitByKey.get(bucketKey);
  if (!entry || now >= entry.resetAt) {
    rateLimitByKey.set(bucketKey, {
      count: 1,
      resetAt: now + RATE_LIMIT_WINDOW_MS,
    });
    return true;
  }
  if (entry.count >= max) return false;
  entry.count += 1;
  return true;
}

function clientIp(req: Request): string {
  const forwarded = req.headers.get("x-forwarded-for");
  if (forwarded) {
    const first = forwarded.split(",")[0]?.trim();
    if (first) return first;
  }
  return (
    req.headers.get("cf-connecting-ip") ??
    req.headers.get("x-real-ip") ??
    "unknown"
  );
}

/** Accept legacy JWT anon keys after Supabase moved ANON_KEY → publishable. */
function isLegacyProjectAnonJwt(token: string, projectRef: string): boolean {
  try {
    const parts = token.split(".");
    if (parts.length < 2 || !token.startsWith("eyJ")) return false;
    const json = atob(parts[1].replace(/-/g, "+").replace(/_/g, "/"));
    const payload = JSON.parse(json) as { role?: string; ref?: string };
    return payload.role === "anon" && payload.ref === projectRef;
  } catch {
    return false;
  }
}

function projectRefFromUrl(url: string): string {
  try {
    const host = new URL(url).hostname; // {ref}.supabase.co
    return host.split(".")[0] ?? "";
  } catch {
    return "";
  }
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse(
      { error: "method_not_allowed", message: "Usa POST." },
      405,
    );
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    if (!supabaseUrl || !supabaseAnonKey) {
      return jsonResponse(
        {
          error: "misconfigured",
          message: "Supabase no está configurado en el servidor.",
        },
        503,
      );
    }

    const apikeyHeader = req.headers.get("apikey")?.trim() ?? "";
    const authHeader = req.headers.get("Authorization");
    const bearer = authHeader?.startsWith("Bearer ")
      ? authHeader.slice(7).trim()
      : "";

    // Accept publishable / injected anon key, plus legacy JWT anon for this project.
    const publishableKey = Deno.env.get("SUPABASE_PUBLISHABLE_KEY")?.trim() ??
      "";
    const acceptedProjectKeys = new Set(
      [supabaseAnonKey, publishableKey].filter((k) => k.length > 0),
    );
    const projectRef = projectRefFromUrl(supabaseUrl);

    const isProjectKey = (token: string) =>
      acceptedProjectKeys.has(token) ||
      (projectRef.length > 0 && isLegacyProjectAnonJwt(token, projectRef));

    const presentedProjectKey =
      (apikeyHeader && isProjectKey(apikeyHeader) ? apikeyHeader : "") ||
      (bearer && isProjectKey(bearer) ? bearer : "");
    if (!presentedProjectKey) {
      return jsonResponse(
        {
          error: "missing_auth",
          message: "Se requiere la clave anon/publishable de Supabase.",
        },
        401,
      );
    }

    // Optional user session: Bearer user JWT (not a project API key).
    let userId: string | null = null;
    if (bearer && !isProjectKey(bearer)) {
      const supabase = createClient(supabaseUrl, supabaseAnonKey, {
        global: { headers: { Authorization: `Bearer ${bearer}` } },
      });
      const {
        data: { user },
      } = await supabase.auth.getUser();
      if (user?.id) userId = user.id;
      // Invalid/expired user JWT → treat as anon if apikey was valid (guest-friendly).
    }

    const rateBucket = userId
      ? `user:${userId}`
      : `anon:${clientIp(req)}`;
    const rateMax = userId ? RATE_LIMIT_AUTHED_MAX : RATE_LIMIT_ANON_MAX;
    if (!checkRateLimit(rateBucket, rateMax)) {
      return jsonResponse(
        {
          error: "rate_limited",
          message: "Demasiadas búsquedas. Espera un minuto.",
        },
        429,
      );
    }

    const youtubeKey = Deno.env.get("YOUTUBE_API_KEY");
    if (!youtubeKey) {
      return jsonResponse(
        {
          error: "misconfigured",
          message:
            "Búsqueda no configurada en el servidor (falta YOUTUBE_API_KEY).",
        },
        503,
      );
    }

    let body: { q?: unknown; maxResults?: unknown } = {};
    try {
      body = await req.json();
    } catch {
      return jsonResponse(
        { error: "invalid_body", message: "Cuerpo JSON inválido." },
        400,
      );
    }

    const q = typeof body.q === "string" ? body.q.trim() : "";
    if (q.length < 1) {
      return jsonResponse(
        { error: "invalid_query", message: "Escribe algo para buscar." },
        400,
      );
    }
    if (q.length > MAX_QUERY_LEN) {
      return jsonResponse(
        { error: "invalid_query", message: "Consulta demasiado larga." },
        400,
      );
    }

    const requested =
      typeof body.maxResults === "number" && Number.isFinite(body.maxResults)
        ? Math.floor(body.maxResults)
        : DEFAULT_MAX_RESULTS;
    const maxResults = Math.min(Math.max(requested, 1), 25);

    const apiUrl = new URL("https://www.googleapis.com/youtube/v3/search");
    apiUrl.searchParams.set("part", "snippet");
    apiUrl.searchParams.set("type", "video");
    apiUrl.searchParams.set("q", q);
    apiUrl.searchParams.set("maxResults", String(maxResults));
    apiUrl.searchParams.set("key", youtubeKey);

    const ytRes = await fetch(apiUrl.toString());
    const ytJson = await ytRes.json();

    if (!ytRes.ok) {
      const reason =
        ytJson?.error?.errors?.[0]?.reason ??
        ytJson?.error?.status ??
        "";
      const ytMessage = ytJson?.error?.message ?? "";
      console.error("YouTube API error", ytRes.status, reason, ytMessage);

      if (
        ytRes.status === 403 &&
        (reason === "quotaExceeded" ||
          reason === "dailyLimitExceeded" ||
          reason === "RESOURCE_EXHAUSTED")
      ) {
        return jsonResponse(
          {
            error: "quota_exceeded",
            message:
              "Cuota de YouTube agotada por hoy. Prueba más tarde.",
          },
          503,
        );
      }

      if (
        reason === "keyInvalid" ||
        reason === "badRequest" ||
        (typeof ytMessage === "string" &&
          /API key|api key|invalid/i.test(ytMessage))
      ) {
        return jsonResponse(
          {
            error: "misconfigured",
            message:
              "Búsqueda no configurada en el servidor (YOUTUBE_API_KEY inválida o API no habilitada).",
          },
          503,
        );
      }

      return jsonResponse(
        {
          error: "upstream_error",
          message: "Error al buscar en YouTube.",
        },
        502,
      );
    }

    const items = (ytJson.items ?? []) as YtSearchItem[];
    const results = items
      .filter((item) => item.id?.videoId && item.snippet?.title)
      .map((item) => ({
        videoId: item.id!.videoId as string,
        title: item.snippet!.title as string,
        channelTitle: item.snippet!.channelTitle ?? "YouTube",
        thumbnailUrl:
          item.snippet!.thumbnails?.medium?.url ??
          item.snippet!.thumbnails?.default?.url ??
          null,
      }));

    return jsonResponse({ results, query: q }, 200);
  } catch (err) {
    console.error("youtube-search unhandled", err);
    return jsonResponse(
      { error: "internal", message: "Error interno del servidor." },
      500,
    );
  }
});
