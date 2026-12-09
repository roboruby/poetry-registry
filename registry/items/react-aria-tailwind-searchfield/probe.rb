# frozen_string_literal: true

# Inside a field the hint and the error describe the input itself, and the
# invalid field's input carries aria-invalid, so its group wears the
# destructive border. None of it lands on the wrapper.
hint = "#ria-tw-sf-hint"
bad = "#ria-tw-sf-bad"
wrapper = ->(input) { js(%(document.querySelector('#{input}').closest('[data-slot="search-field"]').hasAttribute("aria-describedby"))) }

expect("the hint describes its input") { attr(hint, "aria-describedby") == "ria-tw-sf-hint-hint" && text("#ria-tw-sf-hint-hint") == "Find a project by name." }
expect("the hint's input is not invalid") { attr(hint, "aria-invalid").nil? }
expect("the error describes its input") { attr(bad, "aria-describedby") == "ria-tw-sf-bad-error" && text("#ria-tw-sf-bad-error") == "Enter at least three characters." }
expect("the input under the error is invalid") { attr(bad, "aria-invalid") == "true" }
expect("no wrapper carries the description") { !wrapper.(hint) && !wrapper.(bad) }
expect("the invalid group's border is the destructive colour, the other one's is not") do
  js(%((() => { const border = (id) => getComputedStyle(document.querySelector(id).closest('[data-slot="search-field-group"]')).borderTopColor; const error = getComputedStyle(document.querySelector("#ria-tw-sf-bad-error")).color; return border('#{bad}') === error && border('#{hint}') !== error })()))
end
