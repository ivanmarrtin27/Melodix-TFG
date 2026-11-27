import { scoreSearchMatch } from '@/lib/resolve-match';

describe('scoreSearchMatch', () => {
  it('scores higher when title and artist tokens appear', () => {
    const good = scoreSearchMatch(
      {
        title: 'Bad Bunny - Monaco (Official Video)',
        channelTitle: 'Bad Bunny',
      },
      'Monaco',
      'Bad Bunny',
    );
    const weak = scoreSearchMatch(
      { title: 'Despacito', channelTitle: 'Luis Fonsi' },
      'Monaco',
      'Bad Bunny',
    );
    expect(good).toBeGreaterThan(weak);
    expect(weak).toBeLessThan(2);
  });
});
