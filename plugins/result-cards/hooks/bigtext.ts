// A two-row block-letter font: the terminal has one font size, so headings
// are drawn bigger out of half-block characters instead.

const FONT: Record<string, [string, string]> = {
  A: ['▄▀█', '█▀█'],
  C: ['█▀▀', '█▄▄'],
  D: ['█▀▄', '█▄▀'],
  E: ['█▀▀', '██▄'],
  G: ['█▀▀', '█▄█'],
  I: ['█', '█'],
  M: ['█▀▄▀█', '█ ▀ █'],
  N: ['█▄ █', '█ ▀█'],
  O: ['█▀█', '█▄█'],
  S: ['█▀▀', '▄▄█'],
  T: ['▀█▀', ' █ '],
  ' ': [' ', ' '],
}

/** The word as two rows of block letters (unknown letters drawn as-is). */
export function bigText(word: string): [string, string] {
  const top: string[] = []
  const bottom: string[] = []
  for (const ch of word.toUpperCase()) {
    const glyph = FONT[ch] ?? [ch, ' '.repeat(ch.length)]
    top.push(glyph[0])
    bottom.push(glyph[1])
  }
  return [top.join(' '), bottom.join(' ')]
}
