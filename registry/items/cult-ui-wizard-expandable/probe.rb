# frozen_string_literal: true

# The sign-up wizard: the first tab opens Account with Back and Next
# disabled; a press on Profile with empty fields stays on Account and
# focuses Full name, with only a name it focuses Email; a valid email
# enables Next, which shows Profile and focuses its tab; Back returns;
# ArrowRight on a tab moves; Escape closes and focuses the first tab; the
# values stay through a close; a second press on the open tab closes, and
# so does a press outside. From closed, Profile opens directly; the bio
# needs three words, the plan a choice; Review echoes every answer, and
# Finish shows the original's message. Every delayed state is polled.
eventually = lambda do |seconds = 2, &check|
  deadline = Time.now + seconds
  loop do
    break true if check.call
    break false if Time.now > deadline

    sleep 0.05
  end
end

wizard = "#wizard-signup"
tab = ->(value) { %(#{wizard} [role="tab"][data-value="#{value}"]) }
step = ->(value) { %(#{wizard} [role="tabpanel"][data-value="#{value}"]) }
next_button = ->(value) { %(#{step.(value)} [data-community--cult-ui-wizard-expandable-target="next"]) }
back_button = ->(value) { %(#{step.(value)} [data-action*="cult-ui-wizard-expandable#back"]) }
finish = %(#{step.('review')} [data-community--cult-ui-wizard-expandable-target="finish"])
panel = %(#{wizard} [data-slot="cult-ui-wizard-expandable-panel"])
disabled = ->(selector) { js(%(document.querySelector('#{selector}').disabled)) }
focused = -> { js("document.activeElement?.id || ''") }
shown = ->(value) { visible?(step.(value)) && count(%(#{wizard} [role="tabpanel"]:not([hidden]))) == 1 }

js(<<~JS)
  (() => {
    window.wizardEvents = []
    for (const name of ["blocked", "navigate", "complete"]) {
      document.addEventListener(`community--cult-ui-wizard-expandable:${name}`, (event) => window.wizardEvents.push([name, event.detail.to ?? event.detail.active]))
    }
    return true
  })()
JS

expect("the wizard rests closed, its panel hidden") { attr(panel, "hidden") && !visible?(panel) }

click tab.("account")
expect("the first tab opens Account") { eventually.call { shown.("account") } }
expect("its tab is selected") { attr(tab.("account"), "aria-selected") == "true" }
expect("Back is disabled on the first step") { disabled.(back_button.("account")) }
expect("Next is disabled while the fields are empty") { disabled.(next_button.("account")) }

click tab.("profile")
expect("pressing Profile with empty fields stays on Account") { shown.("account") && attr(tab.("profile"), "aria-selected") == "false" }
expect("and focuses Full name") { eventually.call { focused.() == "wizard-account-name" } }
expect("the move was refused with a blocked event") { js("window.wizardEvents").include?(%w[blocked profile]) }

type "Ada"
click tab.("profile")
expect("with only a name, the press focuses Email") { eventually.call { focused.() == "wizard-account-email" } }
expect("and Next is still disabled") { disabled.(next_button.("account")) }
type "ada@example"
expect("an email with no dot keeps Next disabled") { disabled.(next_button.("account")) }
type ".com"
expect("a valid email enables Next") { eventually.call { !disabled.(next_button.("account")) } }

click next_button.("account")
expect("Next shows Profile") { eventually.call { shown.("profile") } }
expect("and focuses its tab") { focused.() == js(%(document.querySelector('#{tab.("profile")}').id)) }
expect("a navigate event went before the move") { js("window.wizardEvents").include?(%w[navigate profile]) }
note("the rail's scroll after Next", js(%(document.querySelector('#{wizard} [data-slot="scroll-area-viewport"]').scrollLeft)))

click back_button.("profile")
expect("Back shows Account with Profile's fields empty") { eventually.call { shown.("account") } }
expect("and focuses its tab") { focused.() == js(%(document.querySelector('#{tab.("account")}').id)) }

js(%(document.querySelector('#{tab.("account")}').focus()))
press "ArrowRight"
expect("ArrowRight on a tab moves to the next step") { eventually.call { shown.("profile") } }
expect("and takes the focus there") { focused.() == js(%(document.querySelector('#{tab.("profile")}').id)) }

press "Escape"
expect("Escape closes the wizard") { eventually.call { attr(panel, "hidden") && !visible?(panel) } }
expect("and focuses the first tab") { focused.() == js(%(document.querySelector('#{tab.("account")}').id)) }
expect("and clears the step") { attr(tab.("profile"), "aria-selected") == "false" }

click tab.("account")
expect("reopening keeps what was typed") do
  eventually.call { shown.("account") } && value("#wizard-account-name") == "Ada" &&
    value("#wizard-account-email") == "ada@example.com"
end
click tab.("account")
expect("a second press on the open tab closes it") { eventually.call { !visible?(panel) } }

click tab.("account")
expect("Account opens again") { eventually.call { shown.("account") } }
click "section:has(#wizard-signup) h2"
expect("a press outside the wizard closes it") { eventually.call { !visible?(panel) } }

click tab.("profile")
expect("from closed, Profile opens directly with no check") { eventually.call { shown.("profile") } }
focus "#wizard-headline"
type "Design engineer"
focus "#wizard-bio"
type "Ships things"
expect("a two-word bio keeps Next disabled") { disabled.(next_button.("profile")) }
type " daily"
expect("three words enable Next") { eventually.call { !disabled.(next_button.("profile")) } }

click next_button.("profile")
expect("Next shows Organization") { eventually.call { shown.("organization") } }
focus "#wizard-org-name"
type "Acme"
click next_button.("organization")
expect("Next shows Plan") { eventually.call { shown.("plan") } }
expect("Next is disabled until a plan is chosen") { disabled.(next_button.("plan")) }
js(<<~JS)
  (() => {
    const select = document.querySelector("#wizard-plan")
    select.value = "pro"
    return select.dispatchEvent(new Event("change", { bubbles: true }))
  })()
JS
expect("choosing Pro enables Next") { eventually.call { !disabled.(next_button.("plan")) } }

click next_button.("plan")
expect("Next shows Review") { eventually.call { shown.("review") } }
review = ->(id) { text(%(#{step.('review')} [data-cult-ui-wizard-expandable-echo="#{id}"])) }
expect("Review shows the typed values") do
  review.("wizard-account-name") == "Ada" && review.("wizard-account-email") == "ada@example.com" &&
    review.("wizard-headline") == "Design engineer" && review.("wizard-bio") == "Ships things daily" &&
    review.("wizard-org-name") == "Acme" && review.("wizard-plan") == "Pro"
end
expect("the hint shows before Finish") { visible?(%(#{wizard} [data-cult-ui-wizard-expandable-when="incomplete"])) }

click finish
expect("Finish shows the message") do
  eventually.call { visible?(%(#{wizard} [data-cult-ui-wizard-expandable-when="complete"])) }
end
expect("in place of the hint") { !visible?(%(#{wizard} [data-cult-ui-wizard-expandable-when="incomplete"])) }
expect("the message is the original's") do
  text(%(#{wizard} [data-cult-ui-wizard-expandable-when="complete"])) ==
    "complete ran. Reset the controlled demo to clear this message."
end
expect("and a complete event went out") { js("window.wizardEvents").include?(%w[complete review]) }
