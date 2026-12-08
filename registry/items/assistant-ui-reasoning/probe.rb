# frozen_string_literal: true

# While a group streams, its running part's Markdown ends in the pulsing
# dot, as the original's MarkdownText does; a finished group, and a part
# left "running" in a finished message, show none. Only the panel's root
# carries a part_ id, so ids stay unique.
markdown = '[data-slot="assistant-ui-reasoning-text"] > [data-slot="assistant-ui-markdown-text"]'
dots = lambda do
  js(<<~JS)
    [...document.querySelectorAll('#{markdown}')].map((element) =>
      [...element.querySelectorAll("*")].some((child) => getComputedStyle(child, "::after").content.includes("●")))
  JS
end

expect("only the running part is marked running") do
  js(%([...document.querySelectorAll('#{markdown}')].map((element) => element.dataset.status || "").join())) == ",,,,,running,"
end
expect("and only its Markdown ends in the dot") { dots.call == [ false, false, false, false, false, true, false ] }
expect("the dot follows the last thing written") do
  js(%((() => { const element = document.querySelectorAll('#{markdown}')[5]; const last = element.lastElementChild; return last.tagName === "P" && getComputedStyle(last, "::after").content.includes("●") })()))
end
expect("every id on the page is unique") do
  js(%((() => { const ids = [...document.querySelectorAll("[id]")].map((element) => element.id); return new Set(ids).size === ids.length })()))
end
