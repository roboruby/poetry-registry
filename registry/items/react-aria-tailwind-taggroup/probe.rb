# frozen_string_literal: true

# The field around the Topics group shows its description and its error
# under the tags and points the grid at both; the description is the
# original's 12px line and the error its 14px line in the destructive
# colour, each 8px under what precedes it.
grid = '[aria-labelledby$="-label"][aria-describedby]'
error = "#ria-tw-tg-topics-error"
hint = "#ria-tw-tg-topics-hint"

expect("one grid is described, the Topics group's") { count(grid) == 1 && js(%(document.querySelector('#{grid}').closest('[data-slot="field"]').querySelector('[data-slot="tag-group-label"]').textContent.trim())) == "Topics" }
expect("its description names the error, then the hint") { attr(grid, "aria-describedby") == "ria-tw-tg-topics-error ria-tw-tg-topics-hint" }
expect("the error reads under the tags") { text(error) == "Remove a topic to save." && js(%(document.querySelector('#{error}').getBoundingClientRect().top > document.querySelector('#{grid}').getBoundingClientRect().bottom)) }
expect("the error is 14px") { js(%(getComputedStyle(document.querySelector('#{error}')).fontSize)) == "14px" }
expect("the description is 12px") { js(%(getComputedStyle(document.querySelector('#{hint}')).fontSize)) == "12px" }
expect("the description is the muted colour") do
  js(%((() => { const d = document.createElement("div"); d.style.color = "var(--muted-foreground)"; document.body.append(d); const muted = getComputedStyle(d).color; d.remove(); return getComputedStyle(document.querySelector('#{hint}')).color === muted })()))
end
expect("8px separate the tags, the description and the error") do
  js(%((() => { const box = (s) => document.querySelector(s).getBoundingClientRect(); const group = document.querySelector('#{grid}').closest('[data-slot="tag-group"]').getBoundingClientRect(); return Math.round(box('#{hint}').top - group.bottom) === 8 && Math.round(box('#{error}').top - box('#{hint}').bottom) === 8 })()))
end
expect("the tags keep their own colours inside the invalid field") do
  js(%((() => { const label = document.querySelector('#{grid}').closest('[data-slot="tag-group"]').querySelector('[data-slot="tag-group-label"]'); return getComputedStyle(label).color !== getComputedStyle(document.querySelector('#{error}')).color })()))
end
