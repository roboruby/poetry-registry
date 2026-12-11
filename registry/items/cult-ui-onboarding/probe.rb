# frozen_string_literal: true

# "Open Headless Onboarding" opens the dialog on step 1, named by its title.
# Next walks the three feature tabs (the chosen tab and the picture move,
# only the chosen tab shows its description), then reaches step 2 with Next
# disabled. A role shows question 2 after a moment; "Back to question 1"
# goes back; a goal moves on to step 3, its dots marking steps 1 and 2 done.
# Back lands on step 2's question 2 with the goal kept and Next enabled,
# Back again on step 1's last tab. The arrow keys move between the tabs,
# taking focus. Start Creating closes the dialog, dispatches complete and
# brings the card back to step 1; Escape closes it and focus returns to the
# trigger.
js("(() => { window.onboardingEvents = []; ['change', 'complete'].forEach((name) => document.addEventListener(" \
   "'community--cult-ui-onboarding:' + name, (event) => window.onboardingEvents.push([name, event.detail]))); return true })()")

# Polls a check until it holds or the time runs out.
within = lambda do |seconds = 2, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.1
  end
  true
end
root = "#onboarding"
opened = -> { js("document.querySelector('#onboarding-dialog dialog')?.open === true") }
step = -> { js("Array.from(document.querySelectorAll('#{root} [data-slot=\"cult-ui-onboarding-step\"]')).findIndex((step) => !step.hidden) + 1") }
tab = -> { js("Array.from(document.querySelectorAll('#{root} [role=\"tab\"]')).findIndex((tab) => tab.getAttribute('aria-selected') === 'true')") }
picture = -> { js("Array.from(document.querySelectorAll('#{root} [data-slot=\"cult-ui-onboarding-image\"]')).find((image) => !image.hidden)?.getAttribute('src')") }
question = -> { js("Array.from(document.querySelectorAll('#{root} [data-slot=\"cult-ui-onboarding-question\"]')).findIndex((question) => !question.hidden) + 1") }
dots = -> { js("Array.from(document.querySelectorAll('#{root} [data-slot=\"cult-ui-onboarding-dot\"]')).map((dot) => dot.dataset.state).join(' ')") }
button = ->(slot) { "#{root} [data-community--cult-ui-onboarding-target~=\"#{slot}\"]" }
disabled = ->(slot) { js("document.querySelector(#{button.(slot).to_json}).disabled") }
named = -> { js("(() => { const dialog = document.querySelector('#onboarding-dialog dialog'); return document.getElementById(dialog.getAttribute('aria-labelledby'))?.innerText.trim() })()") }
image = ->(name) { "https://www.cult-ui.com/component-images/onboarding/onboarding-#{name}.png" }

click text: "Open Headless Onboarding"
expect("the trigger opens the dialog on step 1, its first tab chosen") { within.() { opened.() } && step.() == 1 && tab.().zero? }
expect("the dialog is named by the step's title, and its own header is not drawn") do
  named.() == "Welcome to AI SDK Agents" && !visible?("#onboarding-dialog [data-slot=\"dialog-header\"]")
end
expect("the dialog is 768 px wide at most and the card sits in the muted frame") do
  js("document.querySelector('#onboarding-dialog dialog').getBoundingClientRect().width") <= 768 &&
    js("document.querySelector('#{root}').parentElement.classList.contains('bg-muted')")
end
expect("the progress bar reads step 1 of 3, its first dot active") do
  attr("#{root} [role=\"progressbar\"]", "aria-valuenow") == "1" && attr("#{root} [role=\"progressbar\"]", "aria-label") == "Step 1 of 3" &&
    dots.() == "active inactive inactive"
end
expect("Back is disabled on the first tab, the picture is the first feature's") { disabled.("back") && picture.() == image.("source-code") }
expect("only the chosen tab shows its description") do
  visible?(text: "Browse and copy the complete source code for every pattern directly from the Source Code tab.") &&
    !visible?(text: "Copy agent skills and critical files to supercharge your AI-powered workflows.")
end
shot "step-1"

click button.("next")
expect("Next chooses the second tab, its picture and description") do
  within.() { tab.() == 1 } && picture.() == image.("skills") && step.() == 1 &&
    visible?(text: "Copy agent skills and critical files to supercharge your AI-powered workflows.")
end
expect("Back is enabled from the second tab") { !disabled.("back") }
click button.("next")
expect("Next chooses the third tab") { within.() { tab.() == 2 } && picture.() == image.("nextjs") }
click button.("next")
expect("Next from the last tab reaches step 2, its title naming the dialog") do
  within.() { step.() == 2 } && named.() == "Personalize your experience" && dots.() == "completed active inactive"
end
expect("Next is disabled on step 2 until a goal is chosen, question 1 shown") { disabled.("next") && question.() == 1 }
expect("focus that was on Next moves to the first role") { within.() { js("document.activeElement?.value") == "designer" } }
click button.("next")
expect("a disabled Next does nothing") { step.() == 2 }
shot "step-2-question-1"

click text: "Founder"
expect("a role shows as chosen at once") { js("document.querySelector('#{root} input[value=\"founder\"]').closest('label').dataset.state") == "selected" }
expect("question 2 shows after a moment") { within.() { question.() == 2 } }
expect("Next is still disabled") { disabled.("next") }
shot "step-2-question-2"
click text: "Back to question 1"
expect("Back to question 1 shows question 1 again, Founder still chosen") do
  within.() { question.() == 1 } && js("document.querySelector('#{root} input[value=\"founder\"]').checked")
end
click text: "Designer"
expect("another role moves on to question 2 again") { within.() { question.() == 2 } }
click text: "RAG & search"
expect("a goal moves on to step 3, its dots marking steps 1 and 2 done") do
  within.() { step.() == 3 } && dots.() == "completed completed active"
end
expect("step 3 shows the tips beside its picture and Start Creating in place of Next") do
  js("document.querySelector('#{root} [data-slot=\"cult-ui-onboarding-tips-title\"]')?.textContent") == "Tips" &&
    visible?("#{root} [data-slot=\"cult-ui-onboarding-tips-image\"]") && count("#{root} [data-slot=\"cult-ui-onboarding-tip\"]") == 3 &&
    visible?(button.("complete")) && !visible?(button.("next")) && text(button.("complete")) == "Start Creating"
end
expect("each step change dispatched change") { js("window.onboardingEvents.filter(([name]) => name === 'change').map(([, detail]) => detail.step + '.' + detail.subStep).join(' ')") == "1.1 1.2 2.0 3.0" }
shot "step-3"

click button.("back")
expect("Back lands on step 2's question 2, the goal kept and Next enabled") do
  within.() { step.() == 2 } && question.() == 2 && js("document.querySelector('#{root} input[value=\"rag\"]').checked") && !disabled.("next")
end
click button.("back")
expect("Back again lands on step 1's last tab") { within.() { step.() == 1 } && tab.() == 2 && picture.() == image.("nextjs") }

focus "#{root} [role=\"tab\"][aria-selected=\"true\"]"
press "ArrowLeft"
expect("ArrowLeft chooses the tab before and takes focus") do
  within.() { tab.() == 1 } && js("document.activeElement === document.querySelectorAll('#{root} [role=\"tab\"]')[1]")
end
press "ArrowRight"
expect("ArrowRight chooses the next tab") { within.() { tab.() == 2 } && picture.() == image.("nextjs") }
press "ArrowRight"
expect("ArrowRight stops at the last tab") { tab.() == 2 }
click "#{root} [role=\"tab\"][data-index=\"0\"]"
expect("a click on a tab chooses it") { within.() { tab.().zero? } && picture.() == image.("source-code") }

3.times { click button.("next") }
within.() { step.() == 2 }
expect("step 2 opens on question 2 once the goal is chosen") { question.() == 2 && !disabled.("next") }
click button.("next")
within.() { step.() == 3 }
click button.("complete")
expect("Start Creating closes the dialog and dispatches complete") do
  within.() { !opened.() } && js("window.onboardingEvents.some(([name]) => name === 'complete')")
end
expect("the card is back on step 1 for the next opening") { within.() { step.() == 1 && tab.().zero? } }

click text: "Open Headless Onboarding"
expect("the trigger opens it again on step 1") { within.() { opened.() } && step.() == 1 }
press "Escape"
expect("Escape closes it") { within.() { !opened.() } }
expect("and focus returns to the trigger") { within.() { active == "button button Open Headless Onboarding" } }
