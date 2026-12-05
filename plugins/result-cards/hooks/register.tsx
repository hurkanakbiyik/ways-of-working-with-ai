// Result Cards mod: when a reply holds a Result Card (the markdown card, or
// one of the two older fenced formats parse.ts reads), the text around it is
// drawn by the engine as usual and the card is drawn underneath as full-width
// colored boxes. Replies without a card are left to the engine.

import type { Register } from 'claude-code'

import { splitCard } from './parse'
import { layoutFor, renderCard } from './card'

export const register: Register = on => {
  on('ui.render', { component: 'AssistantMessage' }, async ($, e, next) => {
    if (e.props.isSummary) return next(e)

    const split = splitCard(e.props.text)
    if (!split) return next(e)

    const ui = $.ui.resolve(e)
    const { Box } = ui
    const columns = e.viewport?.columns ?? 100
    const card = renderCard(ui, split.card, layoutFor(e.surface, columns))

    // The words around the card keep the engine's own drawing. The engine
    // refuses its node under a Box that sets a width, so the wrapper sets none.
    const rest = [split.before, split.after].filter(Boolean).join('\n\n')
    const head = rest ? await next({ ...e, props: { ...e.props, text: rest } }) : null

    return (
      <Box flexDirection="column">
        {head}
        {card}
      </Box>
    )
  })
}
