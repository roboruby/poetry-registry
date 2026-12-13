# frozen_string_literal: true

# The block at rest shows the Workspace step, "1 of 4", Back held and no
# Skip. An emptied URL rewrites its description and shows no error until
# Next, which shows "Enter a URL for the workspace." under it, focuses it
# and turns the step to the error status in the stepper; a reserved URL
# is refused, and the URL typed again clears both. Next with the defaults
# walks to Team (its addresses ready), to Plan ($208 a month) and to
# Review, whose rows read every answer and whose button reads Create
# workspace. Create with the terms box clear shows the box's error and
# focuses it. An address that is not one blocks Team; Skip clears the
# addresses and moves on unchecked. Starter's limit blocks Plan until
# Growth is chosen again. Back returns a step. A name emptied and left by
# a press on Review shows the banner naming Workspace and the error glyph
# on its step, and Go to Workspace returns there. Ticked, Create shows its
# toast once however often it is pressed, and Cancel shows its own.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

block = "[data-slot='astryx-template-form-wizard']"
panel = ->(index) { "#{block} [data-astryx-template-form-wizard-panel='#{index}']" }
step = ->(index) { "#workspace-stepper [data-slot='astryx-component-stepper-step'][data-index='#{index}']" }
press_step = ->(index) { click("#{step.(index)} [data-slot='astryx-component-stepper-target']") }
current = -> { js("document.querySelector(\"#workspace-stepper [aria-current='step']\")?.getAttribute('data-index')") }
figure = ->(name) { text("#{block} [data-astryx-template-form-wizard-figure='#{name}']") }
on_step = ->(index) { current.call == index.to_s && visible?(panel.(index)) }
statuses = lambda do |index|
  js("Array.from(document.querySelectorAll(#{"#{panel.(index)} [data-slot='astryx-component-field-status']".to_json}))" \
     ".filter((status) => status.checkVisibility()).map((status) => status.innerText.trim())")
end
focused = -> { js("document.activeElement?.id") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
# Writes a field's text as a paste would, then tells the page.
set = lambda do |id, words|
  js("(() => { const field = document.getElementById(#{id.to_json}); field.value = #{words.to_json}; " \
     "field.dispatchEvent(new Event('input', { bubbles: true })); return true; })()")
end
next_button = "#{block} [data-astryx-template-form-wizard-next]"
back = "#{block} [data-astryx-template-form-wizard-back]"
skip = "#{block} [data-astryx-template-form-wizard-skip]"
js("(() => { window.__posted = 0; document.addEventListener('submit', (event) => { window.__posted += 1; event.preventDefault() }, true); return true; })()")

# --- at rest -----------------------------------------------------------------

expect("at rest the Workspace step shows, the stepper on it") { soon.call { on_step.(0) && !visible?(panel.(1)) } }
expect("the footer reads 1 of 4 and Next") { figure.("counter") == "1 of 4" && figure.("next") == "Next" }
expect("Back keeps its stop but is held, and there is no Skip") { attr(back, "aria-disabled") == "true" && !visible?(skip) }
expect("the URL's description names it") { text("#workspace-slug-desc") == "terrace.app/northwind-robotics" }
expect("each checked field renders once: no template holds a copy of a field") do
  js(%(Array.from(document.querySelectorAll(#{"#{block} template".to_json})).every((template) => !template.content.querySelector('[data-slot="field"]')))) &&
    %w[name slug invites seats terms].all? { |key| js(%(document.querySelectorAll("#workspace-#{key}").length)) == 1 }
end
click(back)
expect("a press on the held Back does nothing") { stays.call { on_step.(0) } }

# --- an emptied URL on Workspace ------------------------------------------------

set.("workspace-slug", "")
expect("the emptied URL's description reads your-workspace") { soon.call { text("#workspace-slug-desc") == "terrace.app/your-workspace" } }
expect("and shows no error before Next") { stays.call { statuses.(0).empty? } }
click(next_button)
expect("Next shows the URL's error under it") { soon.call { statuses.(0) == [ "Enter a URL for the workspace." ] } }
expect("the URL is marked invalid, described by it") do
  attr("#workspace-slug", "aria-invalid") == "true" && attr("#workspace-slug", "aria-describedby").to_s.split.include?("workspace-slug-status")
end
expect("its error glyph shows in the box") do
  soon.call { count("[data-slot='astryx-component-text-input']:has(#workspace-slug) [data-slot='astryx-component-text-input-status'][data-status='error']") == 1 }
end
expect("focus moves to the URL") { soon.call { focused.call == "workspace-slug" } }
expect("the step stays, its stepper status error") { stays.call { on_step.(0) } && attr(step.(0), "data-status") == "error" }
expect("and the stepper says so") { attr("#{step.(0)} [data-slot='astryx-component-stepper-target']", "aria-label").to_s.end_with?(", error") }
focus("#workspace-slug")
type("admin")
expect("a reserved URL says it is taken") { soon.call { statuses.(0) == [ "terrace.app/admin is already taken." ] } }
set.("workspace-slug", "")
focus("#workspace-slug")
type("northwind-robotics")
expect("the URL typed again clears its error") { soon.call { statuses.(0).empty? && attr("#workspace-slug", "aria-invalid").nil? } }
expect("and the stepper's error with it") { soon.call { attr(step.(0), "data-status").nil? } }

# --- Next through every step with the defaults ---------------------------------

click(next_button)
expect("Next moves to Team") { soon.call { on_step.(1) && !visible?(panel.(0)) } }
expect("which reads 2 of 4, with Skip and Back") do
  figure.("counter") == "2 of 4" && visible?(skip) && attr(back, "aria-disabled").nil?
end
expect("its addresses are ready to invite") { statuses.(1) == [ "3 addresses ready to invite." ] }
expect("the stepper fills Workspace as done") { attr(step.(0), "data-progress") == "completed" }
click(text: "Send invites as soon as the workspace is created")
expect("turning off Send invites takes the note away") { soon.call { !visible?("[data-slot='field']:has(#workspace-note)") } }
expect("and the review says the invites go later") { figure.("review-invitations") == "3 people as Member, sent later" }
click(text: "Send invites as soon as the workspace is created")
expect("turning it on brings the note back") { soon.call { visible?("[data-slot='field']:has(#workspace-note)") } && figure.("review-invitations") == "3 people as Member" }
click(next_button)
expect("Next moves to Plan") { soon.call { on_step.(2) } }
expect("the estimate is $208 a month") do
  figure.("cost-total") == "$208" && figure.("cost-detail") == "8 seats × $26 ($24 plan + $2 add-ons)"
end
expect("the seats say Growth's limit") { text("#workspace-seats-desc") == "Includes you. Growth allows up to 250." }
click(next_button)
expect("Next moves to Review") { soon.call { on_step.(3) } }
expect("whose button reads Create workspace") { figure.("next") == "Create workspace" && figure.("counter") == "4 of 4" }
expect("the review reads every answer") do
  {
    "review-name" => "Northwind Robotics", "review-url" => "terrace.app/northwind-robotics", "review-region" => "US East (N. Virginia)",
    "review-visibility" => "Invite only", "review-invitations" => "3 people as Member", "review-plan" => "Growth · $24/seat",
    "review-addons" => "Audit log export", "review-cost" => "$208 · 8 seats"
  }.all? { |name, words| figure.(name) == words }
end
expect("no step needs attention yet") { !visible?("#{block} [data-astryx-template-form-wizard-outstanding]") }

# --- the terms box -----------------------------------------------------------

click(next_button)
expect("Create with the terms box clear shows its error") { soon.call { statuses.(3) == [ "Accept the terms to create the workspace." ] } }
expect("marks the box invalid, described by the error") do
  attr("#workspace-terms", "aria-invalid") == "true" && attr("#workspace-terms", "aria-describedby").to_s.split.include?("workspace-terms-status")
end
expect("focuses the box and stays on Review") { soon.call { focused.call == "workspace-terms" } && stays.call { on_step.(3) } }
expect("and shows no toast") { toasts.call.empty? }

# --- Team: an address that is not one, then Skip ---------------------------------

press_step.(1)
expect("a press on Team goes back there") { soon.call { on_step.(1) } }
set.("workspace-invites", "amara.diallo@northwind.dev\nnope")
click(next_button)
expect("an address that is not one blocks Team") { soon.call { statuses.(1) == [ "Not a valid email address: nope" ] } }
expect("focus moves to the addresses") { soon.call { focused.call == "workspace-invites" } && stays.call { on_step.(1) } }
click(skip)
expect("Skip moves on to Plan without checking") { soon.call { on_step.(2) } }
expect("and clears what Team collects") { value("#workspace-invites") == "" && value("#workspace-note") == "" }
expect("Team's error is gone with them") { soon.call { attr(step.(1), "data-status").nil? } && statuses.(1).empty? }
expect("Plan shows no Skip") { !visible?(skip) }

# --- Plan: Starter's limit ----------------------------------------------------------

click(text: "Up to 5 members, 3 projects, community support.")
expect("Starter rewrites the seats' limit") { soon.call { text("#workspace-seats-desc") == "Includes you. Starter allows up to 5." } }
expect("and the estimate") { figure.("cost-total") == "$16" && figure.("cost-detail") == "8 seats × $2 ($0 plan + $2 add-ons)" }
click(next_button)
expect("eight seats on Starter block Plan") do
  soon.call { statuses.(2) == [ "Starter tops out at 5 seats. Choose a larger plan or reduce the seat count." ] }
end
expect("focus moves to the seats") { soon.call { focused.call == "workspace-seats" } && stays.call { on_step.(2) } }
click(text: "Unlimited projects, integrations, and standard support.")
expect("Growth again clears the error") { soon.call { statuses.(2).empty? && attr(step.(2), "data-status").nil? } }
click(back)
expect("Back returns to Team, its addresses empty") { soon.call { on_step.(1) } && value("#workspace-invites") == "" }
click(next_button)
expect("Next with no addresses passes Team") { soon.call { on_step.(2) } }
click(next_button)
expect("and Plan") { soon.call { on_step.(3) } }
expect("the review says no invitations") { figure.("review-invitations") == "None" }

# --- a name left empty, found from Review ---------------------------------------------

press_step.(0)
soon.call { on_step.(0) }
set.("workspace-name", "")
press_step.(3)
expect("a press on Review leaves Workspace for it") { soon.call { on_step.(3) } }
expect("where the banner says one step needs attention") do
  soon.call { visible?("#{block} [data-astryx-template-form-wizard-outstanding]") } &&
    text("#{block} [data-astryx-template-form-wizard-outstanding] [data-slot='astryx-component-banner-title']") == "1 step needs attention"
end
expect("naming Workspace and its problem") do
  text("#{block} [data-astryx-template-form-wizard-issue='0']") == "Workspace: Enter a name for the workspace."
end
expect("Workspace's step shows the error glyph") do
  attr(step.(0), "data-status") == "error" &&
    visible?("#{step.(0)} [data-slot='astryx-component-stepper-target'] [data-slot='astryx-component-stepper-indicator'] [data-form='status']")
end
expect("the review shows the empty name") { figure.("review-name") == "—" }
click(text: "Go to Workspace")
expect("Go to Workspace returns there, the name's error showing") do
  soon.call { on_step.(0) } && soon.call { statuses.(0) == [ "Enter a name for the workspace." ] }
end
focus("#workspace-name")
type("Northwind Robotics")
expect("the name typed again clears it and the glyph") do
  soon.call { statuses.(0).empty? && attr(step.(0), "data-status").nil? } &&
    !visible?("#{step.(0)} [data-slot='astryx-component-stepper-target'] [data-slot='astryx-component-stepper-indicator'] [data-form='status']")
end

# --- Create and Cancel --------------------------------------------------------------

press_step.(3)
expect("Review again has no banner") { soon.call { on_step.(3) } && !visible?("#{block} [data-astryx-template-form-wizard-outstanding]") }
click(text: "I agree to the Terms of Service and the Data Processing Addendum")
expect("the ticked box drops its error") { soon.call { statuses.(3).empty? && attr("#workspace-terms", "aria-invalid").nil? } }
create = "Demo: your workspace would be created here"
click(next_button)
expect("Create workspace shows its toast") { soon.call { toasts.call.include?(create) } }
click(next_button)
expect("a second press replaces it") { soon.call { toasts.call.count(create) == 1 } && stays.call { toasts.call.count(create) == 1 } }
expect("nothing posts while create_url is nil") { js("window.__posted").to_i.zero? }
click(text: "Cancel")
expect("Cancel shows its toast") do
  soon.call { toasts.call.include?("Demo: leaving workspace setup would return you to the app here") }
end
