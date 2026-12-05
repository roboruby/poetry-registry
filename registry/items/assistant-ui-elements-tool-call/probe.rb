# frozen_string_literal: true

# Four calls: one running, two finished, one failed. The failed call's X
# is an image named "Failed" that a screen reader is told of; the check
# of a finished call is decoration, and a running call shows neither.
slot = "assistant-ui-elements-tool-call"
failed = "[data-slot=\"#{slot}-failed\"]"
marks = ->(part) { js(%(document.querySelectorAll('[data-slot="#{slot}-#{part}"]').length)) }

expect("two checks and one X for four calls") { marks.call("check") == 2 && marks.call("failed") == 1 }
expect("the X is an image named Failed") { attr(failed, "role") == "img" && attr(failed, "aria-label") == "Failed" }
expect("and is not hidden from a screen reader") { attr(failed, "aria-hidden").nil? }
expect("the running call carries no mark") do
  js(%(document.querySelector('[data-slot="#{slot}"][data-running="true"]').querySelectorAll('[data-slot$="-check"], [data-slot$="-failed"]').length)).zero?
end
