import { approved } from './vinyl-delivery';

const file = {
  id: 1001,
  documentId: '123',
  licenseId: 'fixture',
  sha256: 'a'.repeat(64),
  bytes: 100,
};

it('requires explicit private recording receipts', () => {
  expect(approved().size).toBe(0);
  expect(approved(JSON.stringify([file])).get('123')).toEqual(file);
  expect(() => approved(JSON.stringify([file, file]))).toThrow();
  for (const change of [
    { id: 9999 },
    { bytes: 8388609 },
    { sha256: '../' },
    { licenseId: '' },
    { documentId: 123 },
  ])
    expect(() => approved(JSON.stringify([{ ...file, ...change }]))).toThrow();
});
