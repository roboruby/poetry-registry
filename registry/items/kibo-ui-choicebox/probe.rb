# frozen_string_literal: true

# Clicking a card's text chooses it, the arrows move the choice, and a
# disabled card cannot be chosen. Every state that follows an event is
# polled until it holds.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
radio = ->(group, number) { %(#{group} [role="radio"][data-value="#{number}"]) }
group = "#kibo-ui-choicebox-stacked"
checked = ->(number) { attr(radio.(group, number), "aria-checked") }
native = -> { js(%(document.querySelector('#{group} input[type=radio]:checked')?.value)) }

expect("the first card is chosen from the server") { checked.(1) == "true" && checked.(2) == "false" && native.call == "1" }
expect("the chosen radio holds the Tab stop") { attr(radio.(group, 1), "tabindex") == "0" }

click text: "This is the second option"
expect("clicking the second card's text chooses it") { soon.call { checked.(2) == "true" && checked.(1) == "false" } }
expect("the native radio follows") { soon.call { native.call == "2" } }

focus radio.(group, 2)
press "ArrowUp"
expect("ArrowUp moves the choice back to the first card") { soon.call { checked.(1) == "true" && checked.(2) == "false" } }
expect("the native radio follows the arrow") { soon.call { native.call == "1" } }

press "ArrowDown"
press "ArrowDown"
expect("the arrows skip the disabled card") { soon.call { checked.(3) == "false" && checked.(2) == "true" || checked.(1) == "true" } }

click text: "This option cannot be chosen"
wait 0.3
expect("a disabled card cannot be chosen") { checked.(3) == "false" && attr(radio.(group, 3), "disabled") }

inline = "#kibo-ui-choicebox-inline"
expect("the inline cards sit side by side") do
  js(%(Math.abs(document.querySelector('#{inline} [data-slot="radio-group-card"]:nth-child(1)').getBoundingClientRect().top - document.querySelector('#{inline} [data-slot="radio-group-card"]:nth-child(2)').getBoundingClientRect().top) < 2))
end
