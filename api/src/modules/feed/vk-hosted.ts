import { execFile } from 'node:child_process';

let busy = false;
let resume = 0;
export function hostedSearchEnabled() {
  return [
    'TG_SEARCH_SESSION',
    'TG_API_ID',
    'TG_API_HASH',
    'TG_SEARCH_BOT_ID',
  ].every((k) => Boolean(process.env[k]));
}
export async function hostedSearch(term: string, offset?: string) {
  if (busy || Date.now() < resume) throw new Error('Search busy');
  busy = true;
  try {
    const env: NodeJS.ProcessEnv = {};
    for (const key of [
      'TG_SEARCH_SESSION',
      'TG_API_ID',
      'TG_API_HASH',
      'TG_SEARCH_BOT_ID',
    ])
      env[key] = process.env[key];
    const output = await new Promise<string>((resolve, reject) => {
      const proc = execFile(
        '/opt/vk/bin/python',
        ['-I', '/app/scripts/vk_search.py'],
        { env, timeout: 8500, maxBuffer: 131072, killSignal: 'SIGKILL' },
        (err, out) => {
          if (!err) return resolve(out);
          console.warn('Metadata error', err.killed ? 'timeout' : 'exit');
          reject(new Error('Search unavailable'));
        },
      );
      proc.stdin?.on('error', () => {});
      proc.stdin?.end(JSON.stringify({ term, offset: offset ?? null }));
    });
    const result = JSON.parse(output) as {
      hits?: unknown;
      nextOffset?: unknown;
      wait?: number;
      failure?: string;
    };
    if (result.failure && /^[A-Za-z]{1,64}$/.test(result.failure))
      console.warn('Metadata lookup failed', result.failure);
    if (result.wait) resume = Date.now() + result.wait * 1000;
    return { hits: result.hits, nextOffset: result.nextOffset };
  } finally {
    busy = false;
  }
}
