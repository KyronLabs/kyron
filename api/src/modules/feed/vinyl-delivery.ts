type FileReceipt = {
  id: number;
  documentId: string;
  licenseId: string;
  sha256: string;
  bytes: number;
};

// Private storage only. Never trust search metadata to supply a file path.
export function approved(raw?: string) {
  const files = new Map<string, FileReceipt>();
  if (!raw?.trim()) return files;
  const rows: unknown = JSON.parse(raw);
  if (!Array.isArray(rows) || rows.length > 500)
    throw new Error('Invalid recording list');
  const ids = new Set<number>();
  for (const row of rows as FileReceipt[]) {
    if (
      !row ||
      !Number.isSafeInteger(row.id) ||
      row.id < 1000 ||
      row.id > 99999999 ||
      row.id === 9999 ||
      ids.has(row.id) ||
      typeof row.documentId !== 'string' ||
      !/^\d{1,20}$/.test(row.documentId) ||
      files.has(row.documentId) ||
      typeof row.licenseId !== 'string' ||
      !row.licenseId.trim() ||
      typeof row.sha256 !== 'string' ||
      !/^[a-f0-9]{64}$/.test(row.sha256) ||
      !Number.isSafeInteger(row.bytes) ||
      row.bytes < 1 ||
      row.bytes > 8388608
    )
      throw new Error('Invalid recording');
    ids.add(row.id);
    files.set(row.documentId, row);
  }
  return files;
}
