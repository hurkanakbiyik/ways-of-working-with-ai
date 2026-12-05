// Finds the Result Card in a reply and reads its three sections. The card is
// plain markdown (bold headings and list items, no fence) and runs to the end
// of the reply. The parser still reads the two older formats: a box drawn in
// a ```diff fence and colored by its +/- markers, and the same box in a plain
// ```text fence without the markers.

export type SectionKey = 'done' | 'missing' | 'actions'
export type Card = Record<SectionKey, string[]>
export type Split = { before: string; card: Card; after: string }

const FENCE = /```[a-z]*\n([\s\S]*?)\n```/g

const HEADERS: [RegExp, SectionKey][] = [
  [/WHAT IS DONE\?/, 'done'],
  [/WHAT IS MISSING\?/, 'missing'],
  [/WHAT ACTIONS TO DO\?/, 'actions'],
]

const ITEM = /^(?:✔|✓|✘|•|\d+\.)\s*(.*)$/

// The markdown card: bold (or ###) headings, list items, no fence, so it reads
// well where this mod is not loaded (the phone, the web). It runs to the end.
const MD_START = /^(?:#{1,6}\s*)?\*{0,2}✔\s*what is done\?\*{0,2}\s*$/im
const MD_ITEM = /^(?:[-*•]|\d+\.)\s+(?:[✔✓✘•➜]\s*)?(.*)$/

export function splitCard(text: string): Split | null {
  const md = splitMarkdown(text)
  if (md) return md
  for (const match of text.matchAll(FENCE)) {
    const body = match[1] ?? ''
    if (!/WHAT IS DONE\?/.test(body)) continue
    const card = parseCard(body)
    if (!card) continue
    const start = match.index ?? 0
    return {
      before: text.slice(0, start).trimEnd(),
      card,
      after: text.slice(start + match[0].length).trim(),
    }
  }
  return null
}

export function parseCard(body: string): Card | null {
  const card: Card = { done: [], missing: [], actions: [] }
  let section: SectionKey | null = null

  for (const raw of body.split('\n')) {
    // Drop the diff color marker, then indentation.
    const line = raw.replace(/^[+-] /, '').trimStart()
    const header = HEADERS.find(([re]) => re.test(line))
    if (header) {
      section = header[1]
      continue
    }
    if (!section || line.startsWith('╰')) continue

    const content = line.replace(/^│/, '').trim()
    if (!content) continue

    const list = card[section]
    const item = content.match(ITEM)
    if (item) list.push(item[1] ?? '')
    else if (list.length) list[list.length - 1] += ` ${content}`
    else list.push(content)
  }

  const total = card.done.length + card.missing.length + card.actions.length
  return total > 0 ? card : null
}

function splitMarkdown(text: string): Split | null {
  const match = MD_START.exec(text)
  if (!match) return null
  const card = parseMarkdownCard(text.slice(match.index))
  if (!card) return null
  // A rule (---) right above the card belongs to it, not to the text before.
  const before = text.slice(0, match.index).trimEnd().replace(/\n?-{3,}$/, '').trimEnd()
  return { before, card, after: '' }
}

export function parseMarkdownCard(body: string): Card | null {
  const card: Card = { done: [], missing: [], actions: [] }
  let section: SectionKey | null = null

  for (const raw of body.split('\n')) {
    const line = raw.trim()
    if (!line || /^-{3,}$/.test(line)) continue
    const plain = line.replace(/^#{1,6}\s*/, '').replace(/\*\*/g, '')
    const header = MD_ITEM.test(line) ? undefined : HEADERS.find(([re]) => new RegExp(re.source, 'i').test(plain))
    if (header) {
      section = header[1]
      continue
    }
    if (!section) continue

    const list = card[section]
    const item = line.match(MD_ITEM)
    const text = (item ? (item[1] ?? '') : plain).replace(/\*\*|`/g, '')
    if (item || !list.length) list.push(text)
    else list[list.length - 1] += ` ${text}`
  }

  const total = card.done.length + card.missing.length + card.actions.length
  return total > 0 ? card : null
}

/** "Nothing, task complete." style lines mean the section is empty. */
export function isNothing(items: string[]): boolean {
  return items.length === 0 || (items.length === 1 && /^nothing\b/i.test(items[0] ?? ''))
}
