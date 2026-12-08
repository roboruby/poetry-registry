# frozen_string_literal: true

# Each row's id is the original's key: the card's id, the cycle, the row's
# place and its text. A Turbo morph pairs rows by it, so a row whose key
# holds is kept (its fade does not play again) and a row whose key changed
# is a new element (its fade plays). The next renders are built here the
# way the server writes them: one line edited, then cycle 1.
card = '[data-slot="assistant-ui-elements-code-diff"]'
row = '[data-slot="assistant-ui-elements-code-diff-row"]'
kept = ->(*) { js(%([...document.querySelectorAll('#{row}')].filter((r, i) => r === window.before[i]).length)) }

js(%(void (window.before = [...document.querySelectorAll('#{row}')])))
expect("every row has its own id, keyed by cycle 0") do
  js(%((() => { const card = document.querySelector('#{card}'); const ids = window.before.map((r) => r.id);
    return new Set(ids).size === ids.length && ids.every((id) => id.startsWith(`${card.id}-0-`)) })()))
end
expect("the same text in two places makes two keys") { js(%(window.before[1].id !== window.before[7].id)) }

js(<<~JS)
  (() => {
    const card = document.querySelector('#{card}')
    const next = card.cloneNode(true)
    const third = next.querySelectorAll('#{row}')[2]
    third.id = third.id.replace(/-[^-]+$/, "-edited")
    third.querySelector('[data-slot="assistant-ui-elements-code-diff-text"]').textContent = "    @orders = Order.none"
    Turbo.morphElements(card, next)
  })()
JS
expect("a morph with one line edited keeps the other twelve rows") { kept.call == 12 }
expect("and draws the edited row anew, so its fade plays") { js(%(document.querySelectorAll('#{row}')[2] !== window.before[2])) }

js(%(void (window.before = [...document.querySelectorAll('#{row}')])))
js(<<~JS)
  (() => {
    const card = document.querySelector('#{card}')
    const next = card.cloneNode(true)
    next.querySelectorAll('#{row}').forEach((r) => { r.id = r.id.replace(`${card.id}-0-`, `${card.id}-1-`) })
    Turbo.morphElements(card, next)
  })()
JS
expect("a morph to cycle 1 draws every row anew") { kept.call.zero? && js(%(document.querySelectorAll('#{row}').length)) == 13 }
