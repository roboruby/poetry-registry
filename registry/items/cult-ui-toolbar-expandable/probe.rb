# frozen_string_literal: true

# The Deployment Workflow toolbar: a step opens its panel on its title and
# card, another step switches to it, the open step closes it, and a press
# outside closes it; Escape inside it closes it and gives the focus back
# to the step; a press glides the bar and its edges fade on the side with
# more to scroll. Then the controlled toolbar's page buttons and the
# status line that follows it. Every delayed state is polled.
eventually = lambda do |seconds = 2, &check|
  deadline = Time.now + seconds
  loop do
    break true if check.call
    break false if Time.now > deadline

    sleep 0.05
  end
end

toolbar = "#toolbar-deployment"
step = ->(value) { %(#{toolbar} [data-slot="cult-ui-toolbar-expandable-trigger"][data-value="#{value}"]) }
content = ->(index) { "#toolbar-deployment-step-#{index}" }
panel = %(#{toolbar} [data-slot="cult-ui-toolbar-expandable-panel"])
viewport = %(#{toolbar} [data-slot="scroll-area-viewport"])
bar = %(#{toolbar} [data-slot="cult-ui-toolbar-expandable-bar"])

expect("the toolbar rests closed, its panel hidden") { attr(panel, "hidden") && !visible?(panel) }
expect("the bar fades on the right, where more steps lie") { !attr(bar, "data-fade-right").nil? && attr(bar, "data-fade-left").nil? }

js(%(document.querySelector('#{step.("customize")}').click()))
expect("a press glides the bar toward its step, and the left edge fades in") do
  eventually.call { js(%(document.querySelector('#{viewport}').scrollLeft)).to_f.positive? && !attr(bar, "data-fade-left").nil? }
end
expect("and that press opened the step") { eventually.call { visible?(content.(2)) } }
click step.("customize")
expect("pressing the open step closes it") { eventually.call { !visible?(panel) && attr(step.("customize"), "aria-expanded") == "false" } }

click step.("setup")
expect("Project Setup opens its panel") { eventually.call { visible?(content.(0)) } }
expect("on its title above the card's title") { text(content.(0)).start_with?("Project Setup Project Setup Initialize your project") }
expect("its step says so") { attr(step.("setup"), "aria-expanded") == "true" && !attr(step.("setup"), "data-active").nil? }
expect("the panel grew to its content") { js(%(document.querySelector('#{panel}').getBoundingClientRect().height)).to_f > 250 }

click step.("configure")
expect("Configuration takes its place") { eventually.call { visible?(content.(1)) && !visible?(content.(0)) } }
expect("and the steps move their marks") do
  attr(step.("configure"), "aria-expanded") == "true" && attr(step.("setup"), "aria-expanded") == "false" &&
    attr(step.("setup"), "data-active").nil?
end

click "section:has(#toolbar-deployment) h2"
expect("a press outside the toolbar closes it") { eventually.call { !visible?(panel) } }
expect("and clears its step") { attr(step.("configure"), "data-active").nil? }

focus step.("upload")
press "Enter"
expect("Enter on a step opens it") { eventually.call { visible?(content.(3)) } }
focus "#deployment-description"
press "Escape"
expect("Escape inside the panel closes it") { eventually.call { !visible?(panel) } }
expect("and the focus is back on the step") { active.include?("Upload Assets") }

status = "section:has(#toolbar-controlled) .font-mono"
controlled = %(#toolbar-controlled [data-slot="cult-ui-toolbar-expandable-panel"])
expect("the status line starts closed with no step") { text(status) == "expanded: false • active: null" }
click '[commandfor="toolbar-controlled"][value="configure"]'
expect("Configuration opens the controlled toolbar on its step") do
  eventually.call { visible?("#toolbar-controlled-step-1") }
end
expect("and the status line follows") { text(status) == "expanded: true • active: configure" }
expect("the Expand button now reads Collapse") { text('[commandfor="toolbar-controlled"][command="--toggle"]') == "Collapse" }
click '[commandfor="toolbar-controlled"][command="--toggle"]'
expect("Collapse closes it and keeps the step") do
  eventually.call { !visible?(controlled) && text(status) == "expanded: false • active: configure" }
end
click '[commandfor="toolbar-controlled"][command="--toggle"]'
expect("Expand opens the step it kept") { eventually.call { visible?("#toolbar-controlled-step-1") } }
click '[commandfor="toolbar-controlled"][command="--reset"]'
expect("Reset closes it and clears the step") do
  eventually.call { !visible?(controlled) && text(status) == "expanded: false • active: null" }
end
click '[commandfor="toolbar-controlled"][command="--toggle"]'
expect("Expand with no step opens the first") do
  eventually.call { visible?("#toolbar-controlled-step-0") && text(status) == "expanded: true • active: setup" }
end
