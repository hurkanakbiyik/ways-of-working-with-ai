import { expect, test } from 'claude-code/testing'

import { parseCard, splitCard } from './parse'
import { bigText } from './bigtext'

const REPLY = [
  'Fixed the popup sizing.',
  '',
  '```diff',
  '+ ╭─ ✔ WHAT IS DONE? ──────────────',
  '+ │',
  '+ │  ✔ Fixed the cut-off popup: sizes to content, one',
  '+ │    question per page',
  '+ │  ✔ Added the idle ping',
  '+ │',
  '- ├─ ✘ WHAT IS MISSING? ───────────',
  '- │',
  '- │  • Clicking not tried by hand',
  '- │',
  '  ├─ ➜ WHAT ACTIONS TO DO? ────────',
  '  │',
  '  │  1. Run /clear',
  '  │  2. Decide: ping only after slow replies?',
  '  │',
  '  ╰───────────────────────────────',
  '```',
].join('\n')

const MESSAGE = {
  plugin: 'result-cards',
  component: 'AssistantMessage',
  requestId: 'msg-1',
  props: { text: REPLY, isFirstOfReply: true },
} as const

test('the card fence is parsed into three sections', async () => {
  const split = splitCard(REPLY)
  expect(split?.before).toBe('Fixed the popup sizing.')
  expect(split?.card.done).toEqual([
    'Fixed the cut-off popup: sizes to content, one question per page',
    'Added the idle ping',
  ])
  expect(split?.card.missing).toEqual(['Clicking not tried by hand'])
  expect(split?.card.actions).toEqual(['Run /clear', 'Decide: ping only after slow replies?'])
})

test('the old text-format card parses too', async () => {
  const old = '╭─ ✔ WHAT IS DONE? ──\n│\n│  ✔ One\n├─ ✘ WHAT IS MISSING? ──\n│  • Nothing - task complete.\n╰──'
  expect(parseCard(old)?.done).toEqual(['One'])
})

test('the markdown card (no fence) parses into three sections', async () => {
  const md = [
    'Fixed the popup sizing.',
    '',
    '---',
    '',
    '**✔ What is done?**',
    '- Fixed the cut-off popup: sizes to content,',
    '  one question per page',
    '- Added the idle ping',
    '',
    '**✘ What is missing?**',
    '- Clicking not tried by hand',
    '',
    '**➜ What actions to do?**',
    '1. Run `/clear`',
    '2. Decide: ping only after slow replies?',
  ].join('\n')
  const split = splitCard(md)
  expect(split?.before).toBe('Fixed the popup sizing.')
  expect(split?.card.done).toEqual([
    'Fixed the cut-off popup: sizes to content, one question per page',
    'Added the idle ping',
  ])
  expect(split?.card.missing).toEqual(['Clicking not tried by hand'])
  expect(split?.card.actions).toEqual(['Run /clear', 'Decide: ping only after slow replies?'])
  expect(split?.after).toBe('')
})

test('block letters are two rows', async () => {
  expect(bigText('DONE')).toEqual(['█▀▄ █▀█ █▄ █ █▀▀', '█▄▀ █▄█ █ ▀█ ██▄'])
})

test('a reply with a card draws the engine text and the card', async ($, on) => {
  on('ui.render', ($, e) => {
    const { Text } = $.ui.resolve(e)
    return <Text>engine: {String((e.props as { text: string }).text)}</Text>
  })

  for (const surface of ['terminal', 'desktop'] as const) {
    const ui = await $.ui.mount({ ...MESSAGE, surface })
    const engine = await ui.find({ type: 'Text', text: /^engine:/ })
    expect(engine?.text).toBe('engine: Fixed the popup sizing.')
    expect((await ui.find({ type: 'Text', text: /Added the idle ping/ }))?.text)
      .toBe('Added the idle ping')
    expect((await ui.find({ type: 'Text', text: /What actions to do\?/ }))?.text)
      .toBe('What actions to do?')
    await ui.unmount()
  }
})

test('a reply without a card is left to the engine', async ($, on) => {
  on('ui.render', ($, e) => {
    const { Text } = $.ui.resolve(e)
    return <Text>engine</Text>
  })
  const ui = await $.ui.mount({
    ...MESSAGE,
    surface: 'terminal',
    props: { text: 'Just an answer.', isFirstOfReply: true },
  })
  expect((await ui.find({ type: 'Text' }))?.text).toBe('engine')
  await ui.unmount()
})
