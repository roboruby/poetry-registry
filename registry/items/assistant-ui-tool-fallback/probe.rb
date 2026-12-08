# frozen_string_literal: true

# A running call with a start and no end ticks its run time every second,
# as the original's useToolCallElapsed does; the server sets the
# started-at value, set here on the running call's trigger. Across a Turbo
# Stream replace, focus in the pending controls goes to the receipt of the
# decision, or, with the controls gone and no receipt, to the trigger. The
# next renders are built here the way the server writes them.
trigger = ->(id) { %(#part_#{id} [data-slot="assistant-ui-tool-fallback-trigger"]) }
duration = -> { js(%(document.querySelector('#{trigger.call("tc_run")} [data-slot="assistant-ui-tool-fallback-duration"]').textContent)) }
seconds = -> { duration.call[/\A(\d+\.\d)s\z/, 1].to_f }

expect("the server's run time shows at rest") { duration.call == "4.2s" }
js(%(void document.querySelector('#{trigger.call("tc_run")}').setAttribute("data-community--assistant-ui-tool-fallback-started-at-value", String(Date.now() - 5000))))
wait 0.3
first = seconds.call
expect("a started-at value ticks the run time from the clock") { first.between?(5.0, 5.9) }
wait 2.2
expect("every second, without a render") { seconds.call.between?(first + 1.9, first + 3.2) }

# The decision is posted and the call comes back settled, with a receipt.
js(%(void document.querySelector('#part_tc_approve [data-slot="assistant-ui-tool-fallback-approval"] button').focus()))
expect("focus starts in the pending controls") { js(%(document.querySelector('#part_tc_approve [data-slot="assistant-ui-tool-fallback-approval"]').contains(document.activeElement))) }
js(<<~JS)
  (() => {
    const old = document.querySelector('#part_tc_approve')
    const next = old.cloneNode(true)
    next.dataset.status = "complete"
    const approval = next.querySelector('[data-slot="assistant-ui-tool-fallback-approval"]')
    approval.insertAdjacentHTML("afterend", '<div data-slot="assistant-ui-tool-fallback-receipt" data-outcome="allowed" data-approval-id="ap_deploy" tabindex="-1"><p>Allowed</p></div>')
    approval.remove()
    old.replaceWith(next)
  })()
JS
wait 0.2
expect("after a replace focus moves to the receipt of the decision") { js("document.activeElement.dataset.slot") == "assistant-ui-tool-fallback-receipt" }

# The request is withdrawn: the call comes back running, with no controls.
js(%(void document.querySelector('#part_tc_ask [data-slot="assistant-ui-tool-fallback-approval"] button').focus()))
js(<<~JS)
  (() => {
    const old = document.querySelector('#part_tc_ask')
    const next = old.cloneNode(true)
    next.dataset.status = "running"
    next.querySelector('[data-slot="assistant-ui-tool-fallback-approval"]').remove()
    old.replaceWith(next)
  })()
JS
wait 0.2
expect("with the controls gone and no receipt, focus moves to the trigger") do
  js(%(document.activeElement === document.querySelector('#{trigger.call("tc_ask")}')))
end
