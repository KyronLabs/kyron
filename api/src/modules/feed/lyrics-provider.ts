// Only grants for the exact recording and synchronized display qualify.
// Never match a song by title, or treat audio rights as lyric rights.
export interface LyricsProvider {
  resolve(reference: string): string;
}

export const licensedLyrics: LyricsProvider = {
  resolve(reference) {
    const raw = process.env.KYRON_SYNCED_LYRICS;
    if (!raw || raw.length > 65536) return '';
    try {
      const grants = JSON.parse(raw) as Record<string, Record<string, unknown>>;
      const grant = grants?.[reference];
      if (
        grant?.synchronizedDisplay !== true ||
        typeof grant.licenseId !== 'string' ||
        !grant.licenseId.trim() ||
        typeof grant.expiresAtMs !== 'number' ||
        !Number.isSafeInteger(grant.expiresAtMs) ||
        grant.expiresAtMs <= Date.now() ||
        typeof grant.lrc !== 'string' ||
        !grant.lrc ||
        grant.lrc.length > 8192
      )
        return '';
      let previous = -1;
      for (const line of grant.lrc.trim().split(/\r?\n/)) {
        const match = /^\[00:([0-5]\d)\.(\d{2})\]\s*\S/.exec(line);
        if (!match) return '';
        const at = Number(match[1]) * 100 + Number(match[2]);
        if (at <= previous) return '';
        previous = at;
      }
      return previous < 0 ? '' : grant.lrc.trim();
    } catch {
      return '';
    }
  },
};
