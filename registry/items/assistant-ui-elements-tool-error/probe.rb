# frozen_string_literal: true

# Retry is live while attempts are left and disabled once they are used
# up, and a card with none left keeps it disabled when its retry ends and
# the server's markup comes back.
retry_button = '[data-slot="assistant-ui-elements-tool-error-retry"]'
disabled = ->(nth) { js(%(document.querySelectorAll('#{retry_button}')[#{nth}].disabled)) }

expect("Retry is live at attempt 2 of 3") { !disabled.call(0) }
expect("and disabled at 3 of 3 and at 1 of 1") { disabled.call(1) && disabled.call(2) }
js(<<~JS)
  (() => {
    const card = document.querySelector("#tool_error_2")
    card.dataset.retrying = "false"
    card.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }))
  })()
JS
expect("the card at 3 of 3 keeps Retry disabled once it is no longer retrying") { disabled.call(1) }
