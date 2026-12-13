# frozen_string_literal: true

# The block at rest has Repository open and every later step waiting
# (disabled, no summary). Pull requests unticked shows the list's message
# at once, turns the step to the error status, puts a count beside
# Continue and holds Continue; ticked again, all three go. Continue
# collapses Repository to "northwind/web · pull requests" with Edit, and a
# press on a disabled step does nothing. Start checks hands on to Connect,
# which runs (a spinner on it and on its first check, "Connect: running"
# in the live region); with the defaults the three automatic steps pass on
# their own, one check a tick, each collapsing to what it found, and Review
# opens with the answers. Enable shows the toast and collapses Review. The
# Pipeline row reopens Pipeline and throws away every automatic result;
# with End-to-end tests ticked the trial run fails on that check, with the
# banner, the paused line and nothing after it. Back to the pipeline
# reopens Pipeline; the Medium runner then lets the trial run pass. Run
# again on a collapsed automatic step runs it again, and Enter on a
# collapsed row reopens it. Another repository rewrites the description,
# the summary (the default branch by its name) and the checks. The timers
# run with motion reduced.

# Polls until the block holds or the deadline (five seconds) passes.
soon = lambda do |seconds = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for the whole hold.
stays = lambda do |seconds = 1, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

block = "[data-slot='astryx-template-form-wizard-inline']"
mark = "data-astryx-template-form-wizard-inline"
step = ->(index) { "#ci-steps > [data-slot='astryx-component-stepper-list'] > [data-slot='astryx-component-stepper-step'][data-index='#{index}']" }
row = ->(index) { "#{step.(index)} > [data-slot='astryx-component-stepper-body'] > [data-slot='astryx-component-stepper-target']" }
look = ->(index) { attr(step.(index), "#{mark}-look") }
panel = ->(index) { "#{block} [#{mark}-panel='#{index}']" }
open = ->(index) { attr(step.(index), "aria-current") == "step" && visible?(panel.(index)) }
figure = ->(name) { js("document.querySelector(#{"#{block} [#{mark}-figure='#{name}']".to_json})?.textContent ?? null") }
summary = ->(index) { visible?("#{block} [#{mark}-end='#{index}']") ? figure.("summary-#{index}") : nil }
statuses = lambda do |index|
  js("Array.from(document.querySelectorAll(#{"#{panel.(index)} [data-slot='astryx-component-field-status']".to_json}))" \
     ".filter((status) => status.checkVisibility()).map((status) => status.innerText.trim())")
end
checks = lambda do |index|
  js("Array.from(document.querySelectorAll(#{"#ci-checks-#{index} [data-slot='astryx-component-stepper-step']".to_json}))" \
     ".filter((row) => !row.hidden).map((row) => [row.querySelector('[data-slot=\"astryx-component-stepper-label\"]').textContent, " \
     "row.getAttribute(#{"#{mark}-look".to_json})])")
end
# The step's own indicator, not its checks'.
spinning = ->(index) { count("#{row.(index)} [data-slot='astryx-component-stepper-indicator'] [data-slot='astryx-component-spinner']") == 1 }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
# A press on a checkbox row's words toggles its box.
tick = ->(words) { click(text: words) }
banner = "#{block} [#{mark}-failure='4']"
paused = "#{block} [#{mark}-paused]"
confirm = ->(index) { click("#{block} [#{mark}-confirm='#{index}']") }

# --- at rest -----------------------------------------------------------------

expect("at rest Repository is open, its rail the current one") { soon.call { open.(0) } }
expect("every later step waits, disabled, with no summary") do
  (1..5).all? { |index| attr(row.(index), "aria-disabled") == "true" && attr(step.(index), "data-disabled") == "" && summary.(index).nil? }
end
expect("the repository's description names its default branch") do
  text("#ci-repo-desc") == "Marketing site and the signed-in dashboard. Default branch is main."
end
expect("nothing is said in the live region yet") { figure.("live") == "" }

# --- a broken human step -------------------------------------------------------

tick.("Pull requests")
expect("Pull requests unticked shows the list's message at once") do
  soon.call { statuses.(0) == [ "Pick at least one event, or nothing would ever start a run.", "One problem above needs fixing first." ] }
end
expect("the step turns to the error status, still open") { attr(step.(0), "data-status") == "error" && open.(0) }
confirm.(0)
expect("Continue is held while the list is empty") { stays.call { open.(0) && summary.(0).nil? } }
tick.("Pull requests")
expect("ticked again, the message, the count and the error status go") do
  soon.call { statuses.(0).empty? && attr(step.(0), "data-status").nil? }
end

# --- the human steps -----------------------------------------------------------

confirm.(0)
expect("Continue opens Pipeline and collapses Repository to what it settled, with Edit") do
  soon.call { open.(1) && !visible?(panel.(0)) && summary.(0) == "northwind/web · pull requests" } &&
    text("#{block} [#{mark}-end='0']") == "northwind/web · pull requests Edit" && attr(step.(0), "data-status") == "success"
end
expect("Repository's row is its way back, named as done") { attr(row.(0), "aria-label") == "Go to step 1: Repository, completed" }
click(row.(5))
expect("a press on a disabled step does nothing") { stays.call(0.6) { open.(1) } }

# --- the automatic steps, passing ------------------------------------------------

confirm.(1)
expect("Start checks hands on to Connect, which runs with a spinner on it") do
  soon.call { open.(2) && look.(2) == "running" && spinning.(2) && figure.("live") == "Connect: running" }
end
expect("Connect's checks name the repository and the trigger, the first running") do
  checks.(2) == [ [ "Authenticating as the Northwind CI app", "running" ], [ "Confirming write access to northwind/web", "plain" ],
                  [ "Registering a webhook for pull requests", "plain" ] ]
end
expect("Pipeline collapses to its jobs, runner and Node version") { summary.(1) == "3 jobs · small runner, 2 GB · Node 22" }
expect("a check lands on the tick, the next one running") do
  soon.call(3) { checks.(2).map(&:last) == %w[success running plain] }
end
expect("the three steps run themselves through to Review") { soon.call(25) { open.(5) } }
expect("each collapses to what it found") do
  [ summary.(2), summary.(3), summary.(4) ] ==
    [ "Connected · webhook #4471 · write access confirmed", "pnpm 11 · Vitest · 1,284 tests found", "3 jobs passed in 7m 21s" ] &&
    (2..4).all? { look.(_1) == "success" } && text("#{block} [#{mark}-end='4']").end_with?("Run again")
end
expect("Review reads the answers back") do
  %w[repo triggers runner toolchain].map { figure.("review-#{_1}") } ==
    [ "northwind/web", "pull requests", "Small, 2 GB · Node 22", "pnpm 11 · Vitest, 1,284 tests" ]
end
expect("nothing failed, so no paused line") { !visible?(paused) }
confirm.(5)
expect("Enable shows its toast once and collapses Review") do
  soon.call { toasts.call == [ "Continuous integration is on" ] } && summary.(5) == "Enabled · 3 jobs gate every merge"
end
expect("the live region says every check passed") { figure.("live") == "All checks passed. Ready to review and enable." }

# --- the failure ---------------------------------------------------------------

click(row.(1))
expect("the Pipeline row reopens Pipeline and throws the automatic results away") do
  soon.call { open.(1) } && (2..5).all? { summary.(_1).nil? && attr(row.(_1), "aria-disabled") == "true" } &&
    (2..4).all? { look.(_1) == "plain" }
end
tick.("End-to-end tests")
confirm.(1)
expect("with End-to-end tests on the Small runner the trial run fails on that check") do
  soon.call(25) { look.(4) == "failed" }
end
expect("its checks show the four jobs, the last failed") do
  checks.(4) == [ [ "Provisioning the small runner", "success" ], [ "Restoring the cache and installing", "success" ],
                  [ "Running lint", "success" ], [ "Running unit tests", "success" ], [ "Running production build", "success" ],
                  [ "Running end-to-end tests", "failed" ] ]
end
expect("the banner names the job and both figures") do
  visible?(banner) && text("#{banner} [data-slot='astryx-component-banner-title']") == "End-to-end tests ran out of memory" &&
    text("#{banner} [data-slot='astryx-component-banner-description']") ==
      "The job asked for 4 GB and the small runner has 2 GB. Size the runner up, or drop the job from the pipeline."
end
expect("the paused line shows and the live region says it failed") do
  visible?(paused) && text(paused) == "Setup is paused at the failed step above. Fix what it found and the remaining checks will pick up from there." &&
    figure.("live") == "Trial run: failed"
end
expect("the chain stops: the trial run stays open and Review waits") do
  stays.call(1.5) { open.(4) && look.(4) == "failed" && attr(row.(5), "aria-disabled") == "true" }
end
expect("the failed step reads as an error, its glyph the failure's") do
  attr(step.(4), "data-status") == "error" && attr(row.(4), "aria-label") == "Go to step 5: Trial run, error" &&
    count("#{step.(4)} > [data-slot='astryx-component-stepper-body'] > [data-slot='astryx-component-stepper-target'] svg[data-slot='icon']") == 1
end
click("#{banner} button", text: nil)
expect("Back to the pipeline reopens Pipeline and resets the automatic steps") do
  soon.call { open.(1) } && !visible?(paused) && !visible?(banner) && (2..4).all? { look.(_1) == "plain" && summary.(_1).nil? }
end
click(text: "Medium · 4 GB")
expect("the Medium runner is chosen") { js("document.querySelector('#ci-runner input[type=radio]:checked')?.value") == "medium" }
confirm.(1)
expect("on the Medium runner the trial run passes and Review opens") { soon.call(25) { open.(5) } }
expect("the trial run ran six checks and sums the four jobs") do
  summary.(4) == "4 jobs passed in 13m 52s" && summary.(1) == "4 jobs · medium runner, 4 GB · Node 22"
end

# --- going back in ---------------------------------------------------------------

click(row.(3))
expect("Run again on Inspect the project runs it again, the trial run reset") do
  soon.call { open.(3) && look.(3) == "running" } && look.(4) == "plain" && summary.(4).nil? && summary.(2) == "Connected · webhook #4471 · write access confirmed"
end
focus(row.(0))
press("Enter")
expect("Enter on a collapsed row reopens it, focus kept on the row") do
  soon.call { open.(0) } && js("document.activeElement === document.querySelector(#{row.(0).to_json})")
end
expect("nothing runs once the human step is open again") { stays.call { open.(0) && look.(2) == "plain" && look.(3) == "plain" } }

# --- another repository ----------------------------------------------------------

click("#ci-repo")
click(text: "northwind/design-system")
expect("another repository rewrites the description with its branch") do
  soon.call { text("#ci-repo-desc") == "Component library published to the internal registry. Default branch is trunk." }
end
tick.("Pushes to the default branch")
confirm.(0)
expect("the summary names the repository, and the default branch by its name") do
  soon.call { open.(1) } && summary.(0) == "northwind/design-system · pull requests and pushes to trunk"
end
confirm.(1)
expect("Connect's checks follow the repository and the triggers") do
  soon.call { open.(2) } &&
    checks.(2).map(&:first) == [ "Authenticating as the Northwind CI app", "Confirming write access to northwind/design-system",
                                 "Registering a webhook for pull requests and pushes to trunk" ]
end
expect("Inspect the project finds that repository's toolchain") { soon.call(12) { summary.(3) == "pnpm 11 · Vitest · 431 tests found" } }
