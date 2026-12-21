// Only metadata crosses the API. Never return a URL supplied by a client.
export interface HostedTrack {
  id: number;
  title: string;
  artist: string;
  credit: string;
  waveform: string;
  lrc: string;
  limit: number;
  provider: string;
  sha1?: string;
  sha256?: string;
  bytes: number;
  url: string;
}
export interface MusicProvider {
  search(term: string): Promise<HostedTrack[]>;
  resolve(id: string): Promise<HostedTrack | null>;
}
