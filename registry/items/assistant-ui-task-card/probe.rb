# frozen_string_literal: true

# An option with confirm: opens its confirm step in place of the choices
# instead of posting, as the original's approval does; Back returns to the
# choices; focus follows both ways, and a Turbo morph keeps the open step.
task = "#part_lane_pr"
opener = %(#{task} button[data-option="allow"])
choices = %(#{task} [data-slot="assistant-ui-task-card-choices"])
step = %(#{task} [data-slot="assistant-ui-task-card-confirm"][data-option="allow"])
hidden = ->(selector) { js(%(document.querySelector('#{selector}').hidden)) }

js("void (window.stayed = true)")
expect("the confirm step starts hidden") { hidden.call(step) && !hidden.call(choices) }
click opener
expect("Allow opens its confirm step without posting") { js("window.stayed === true") && !hidden.call(step) && hidden.call(choices) }
expect("the step names the option and what it grants") do
  text(step) == "Allow? The agent pushes its branch and opens the pull request on GitHub. contents:write pull_requests:write Confirm Back"
end
expect("focus moves to the step") { js("document.activeElement.dataset.slot") == "assistant-ui-task-card-confirm" }

click %(#{step} button[type="button"])
expect("Back returns to the choices") { hidden.call(step) && !hidden.call(choices) }
expect("and focus to Allow") { js("document.activeElement.dataset.option") == "allow" }

click opener
js(<<~JS)
  (() => {
    const root = document.querySelector('#{task}')
    const next = root.cloneNode(true)
    next.querySelector('[data-slot="assistant-ui-task-card-confirm"]').hidden = true
    next.querySelector('[data-slot="assistant-ui-task-card-choices"]').hidden = false
    Turbo.morphElements(root, next)
  })()
JS
wait 0.2
expect("a Turbo morph keeps the open step") { !hidden.call(step) && hidden.call(choices) }
expect("Confirm posts the option") { js(%(document.querySelector('#{step} button[type="submit"]').value)) == "allow" }
