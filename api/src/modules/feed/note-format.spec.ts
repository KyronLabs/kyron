import { validateNoteFormat } from './feed.service';

describe('note formatting', () => {
  const note = { title: 'A', body: '🌊 abc', paper: 'pine' };
  it('accepts legacy notes and separate title and body styles', () => {
    validateNoteFormat(note);
    validateNoteFormat({ ...note, format: [160] });
    validateNoteFormat({ ...note, format: [0, 0, 1, 2, 161, 163, 1] });
  });

  it.each([
    { format: [0, 161, 162, 1] },
    { format: [0, 161, 163, 1, 162, 165, 2] },
    { format: [0, 0, 165, 1] },
    { format: [0, 161, 180, 1] },
    { format: [0, 161, 165] },
    { format: [0, 161, 165, 16384] },
    { format: [224] },
    { format: [0, 161, 165, 1792] },
  ])('rejects malformed formatting %j', ({ format }) => {
    expect(() => validateNoteFormat({ ...note, format })).toThrow(
      'Invalid note formatting',
    );
  });
});
