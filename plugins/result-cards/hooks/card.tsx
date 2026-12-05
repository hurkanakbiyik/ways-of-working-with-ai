// Draws a parsed Result Card: one rounded, colored box per section, block
// letters on the terminal, a large title on surfaces that have type sizes.

import type { Card, SectionKey } from './parse'
import { isNothing } from './parse'
import { bigText } from './bigtext'

type Ui = { Box: any; Text: any }

type SectionStyle = {
  key: SectionKey
  word: string
  caption: string
  color: 'success' | 'error' | 'claude'
  mark: (index: number) => string
  empty: string
}

const DONE: SectionStyle = {
  key: 'done', word: 'DONE', caption: 'What is done?', color: 'success',
  mark: () => '✔', empty: 'Nothing was changed.',
}
const MISSING: SectionStyle = {
  key: 'missing', word: 'MISSING', caption: 'What is missing?', color: 'error',
  mark: () => '✘', empty: 'Nothing, task complete.',
}
const ACTIONS: SectionStyle = {
  key: 'actions', word: 'ACTIONS', caption: 'What actions to do?', color: 'claude',
  mark: i => `${i + 1}.`, empty: "Nothing, you're all set.",
}

export type Layout = { big: boolean; sideBySide: boolean; titleSize: boolean }

/** Pick a layout from the space the surface reports. */
export function layoutFor(surface: string, columns: number): Layout {
  const isTerminal = surface === 'terminal'
  return {
    big: isTerminal && columns >= 60,
    sideBySide: columns >= 130,
    titleSize: !isTerminal,
  }
}

function heading(ui: Ui, s: SectionStyle, count: number, layout: Layout) {
  const { Box, Text } = ui
  const label = count === 1 ? '1 item' : `${count} items`
  const caption = (
    <Box flexDirection="column" alignItems="flex-end">
      <Text bold color={s.color}>{s.caption}</Text>
      <Text dimColor>{count ? label : 'none'}</Text>
    </Box>
  )
  if (!layout.big) {
    return (
      <Box flexDirection="row" justifyContent="space-between">
        <Text bold color={s.color} size={layout.titleSize ? 'title' : undefined}>
          {s.word}
        </Text>
        {caption}
      </Box>
    )
  }
  const [top, bottom] = bigText(s.word)
  return (
    <Box flexDirection="row" justifyContent="space-between">
      <Box flexDirection="column">
        <Text bold color={s.color}>{top}</Text>
        <Text bold color={s.color}>{bottom}</Text>
      </Box>
      {caption}
    </Box>
  )
}

function section(ui: Ui, s: SectionStyle, items: string[], layout: Layout, width: string) {
  const { Box, Text } = ui
  const empty = isNothing(items)
  return (
    <Box key={s.key} flexDirection="column" width={width} borderStyle="round"
      borderColor={s.color} paddingX={3} paddingY={1}>
      {heading(ui, s, empty ? 0 : items.length, layout)}
      <Box flexDirection="column" marginTop={1}>
        {empty ? (
          <Text dimColor>{s.empty}</Text>
        ) : (
          items.map((item, i) => (
            // A blank line between items, none after the last.
            <Box key={`${s.key}-${i}`} flexDirection="row"
              marginBottom={i < items.length - 1 ? 1 : 0}>
              <Box width={4} flexShrink={0}>
                <Text bold color={s.color}>{s.mark(i)}</Text>
              </Box>
              <Box flexGrow={1} flexShrink={1}>
                <Text bold wrap="wrap">{item}</Text>
              </Box>
            </Box>
          ))
        )}
      </Box>
    </Box>
  )
}

/** The whole card, full width; Done and Missing side by side when wide. */
export function renderCard(ui: Ui, card: Card, layout: Layout) {
  const { Box } = ui
  const top = layout.sideBySide ? (
    <Box key="top" flexDirection="row" width="100%" gap={1}>
      {section(ui, DONE, card.done, layout, '50%')}
      {section(ui, MISSING, card.missing, layout, '50%')}
    </Box>
  ) : (
    <Box key="top" flexDirection="column" width="100%">
      {section(ui, DONE, card.done, layout, '100%')}
      {section(ui, MISSING, card.missing, layout, '100%')}
    </Box>
  )
  return (
    <Box flexDirection="column" width="100%" marginTop={1}>
      {top}
      {section(ui, ACTIONS, card.actions, layout, '100%')}
    </Box>
  )
}
