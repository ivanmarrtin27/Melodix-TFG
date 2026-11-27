/** Map Supabase Auth error messages to Spanish UI copy. */
export function mapAuthError(message: string | undefined): string {
  const raw = (message ?? '').toLowerCase();

  if (raw.includes('invalid login credentials')) {
    return 'Email o contraseña incorrectos.';
  }
  if (raw.includes('user already registered') || raw.includes('already been registered')) {
    return 'Ya existe una cuenta con este email.';
  }
  if (raw.includes('password') && (raw.includes('weak') || raw.includes('least') || raw.includes('short'))) {
    return 'La contraseña debe tener al menos 6 caracteres.';
  }
  if (raw.includes('email') && raw.includes('invalid')) {
    return 'Introduce un email válido.';
  }
  if (raw.includes('email not confirmed')) {
    return 'Confirma tu email antes de iniciar sesión (o desactiva la confirmación en Supabase Auth para desarrollo).';
  }
  if (raw.includes('network') || raw.includes('fetch')) {
    return 'Error de red. Comprueba tu conexión.';
  }
  if (!message) {
    return 'Ha ocurrido un error. Inténtalo de nuevo.';
  }
  return message;
}

export function isValidEmail(email: string): boolean {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim());
}
