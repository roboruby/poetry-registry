# frozen_string_literal: true

# The SSO login block at rest shows its email step, with Sign in and
# Continue with SSO aria-disabled until the email is a valid address.
# An address at a provider's domain continues to that provider's step
# (the avatar, the provider, the email in the muted card), whose Continue
# turns busy and stays busy; Use a different email goes back with the email
# kept. Any other address continues to the password step, whose Sign in
# fails at once when empty and after about two seconds of busy when filled.
# Enter in the email continues too.

# Polls until the block holds or the deadline (five seconds unless given) passes.
soon = lambda do |seconds = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for the time given (a second unless given).
stays = lambda do |seconds = 1, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

block = "[data-slot='astryx-template-login-sso']"
target = ->(name) { "#{block} [data-community--astryx-template-login-sso-target='#{name}']" }
step = ->(name) { "#{block} [data-astryx-template-login-sso-step='#{name}']" }
sso = ->(domain) { "#{step.("sso")}[data-astryx-template-login-sso-domain='#{domain}']" }
email = "#login-sso-email"
password = "#login-sso-password"
fallback = "#login-sso-fallback-password"
sign_in = "#{step.("email")} [data-community--astryx-template-login-sso-target='continue'][type='submit'][data-variant='default']"
sso_button = "#{step.("email")} [data-community--astryx-template-login-sso-target='continue'][data-variant='secondary']"
google_continue = "#{sso.("google.com")} [data-variant='default']"
password_sign_in = target.("signIn")
field = "#{block} [data-slot='field']:has(#{fallback})"
message = "#{field} [data-slot='astryx-component-field-status']"
forgot = target.("forgot")

# The h1s a person can see, and what names the section.
headings = -> { js("Array.from(document.querySelectorAll(#{"#{block} h1".to_json})).filter((h) => h.checkVisibility()).map((h) => h.innerText.trim())") }
named = -> { js("document.getElementById(document.querySelector(#{block.to_json}).getAttribute('aria-labelledby'))?.innerText.trim()") }
showing = ->(selector) { js("document.querySelector(#{selector.to_json}).checkVisibility()") }
disabled = ->(button) { attr(button, "aria-disabled") == "true" && attr(button, "disabled").nil? }
enabled = ->(button) { attr(button, "aria-disabled").nil? && attr(button, "disabled").nil? }
busy = lambda do |button|
  attr(button, "aria-busy") == "true" && !attr(button, "data-loading").nil? && count("#{button} [data-slot='spinner']") == 1 &&
    attr(button, "aria-disabled") == "true" && attr(button, "disabled").nil?
end
calm = ->(button) { attr(button, "aria-busy").nil? && attr(button, "data-loading").nil? && count("#{button} [data-slot='spinner']").zero? }
failed = -> { count(message) == 1 && text(message).include?("Incorrect password. Try again.") && attr(fallback, "aria-invalid") == "true" && visible?(forgot) }
clear = -> { count(message).zero? && attr(fallback, "aria-invalid") != "true" && !visible?(forgot) }
into_view = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }
# Empties the email the way a person selecting it all and deleting would.
empty_email = -> { js("(() => { const input = document.querySelector(#{email.to_json}); input.value = ''; input.dispatchEvent(new InputEvent('input', { bubbles: true })); })()") }
focused = ->(selector) { js("document.activeElement === document.querySelector(#{selector.to_json})") }

# A saved demo has no server: hold back any submit the block lets through,
# noting whether the block had already held it back itself.
js(%((() => { window.loginSsoHeld = []; document.querySelector(#{block.to_json}).parentElement.addEventListener("submit", (event) => { window.loginSsoHeld.push(event.defaultPrevented); event.preventDefault(); }); })()))
held = -> { js("window.loginSsoHeld") }

# --- at rest ---------------------------------------------------------------------

expect("the email step shows alone, its h1 naming the section") do
  headings.() == [ "Welcome back" ] && named.() == "Welcome back" && showing.(step.("email")) && !showing.(step.("password"))
end
expect("the fields are named though their labels are hidden") do
  text("label[for='login-sso-email']") == "Work email" && text("label[for='login-sso-password']") == "Password"
end
expect("Sign in and Continue with SSO are aria-disabled at load, still Tab stops") { disabled.(sign_in) && disabled.(sso_button) }
expect("the picture fills the page behind the card") do
  js("(() => { const img = document.querySelector(#{"#{block} > img".to_json}); const box = document.querySelector(#{block.to_json}).getBoundingClientRect(); const own = img.getBoundingClientRect(); return img.complete && img.naturalWidth > 0 && Math.round(own.width) === Math.round(box.width) && Math.round(own.height) === Math.round(box.height); })()")
end

into_view.(sign_in)
click sign_in
expect("a click on the disabled Sign in does nothing") { stays.() { headings.() == [ "Welcome back" ] && showing.(step.("email")) } }

focus email
type "ada"
expect("after typing ada both buttons are still disabled") { disabled.(sign_in) && disabled.(sso_button) }
press "Enter"
expect("Enter with ada does nothing") { stays.() { showing.(step.("email")) } }

type "@google"
expect("ada@google (no dot) is not yet an address") { disabled.(sign_in) && disabled.(sso_button) }
type ".com"
expect("after ada@google.com both buttons are enabled") { soon.() { enabled.(sign_in) && enabled.(sso_button) } }

focus password
type "hunter2"
expect("the email step's password is kept for the password step") { value(fallback) == "hunter2" }

# --- a provider's domain: the provider's step --------------------------------------

into_view.(sso_button)
click sso_button
expect("Continue with SSO shows Sign in with Google Workspace alone") do
  soon.() { headings.() == [ "Sign in with Google Workspace" ] && showing.(sso.("google.com")) && !showing.(step.("email")) }
end
expect("the section is named by the step's h1, which takes focus") do
  named.() == "Sign in with Google Workspace" && focused.("#{sso.("google.com")} h1")
end
expect("the muted card holds the provider and the email") do
  text("#{sso.("google.com")} [data-slot='astryx-component-section']").include?("Google Workspace") &&
    text("#{sso.("google.com")} [data-community--astryx-template-login-sso-target='address']") == "ada@google.com"
end
expect("the avatar is named for the provider and shows its initials") do
  text("#{sso.("google.com")} [data-slot='astryx-component-avatar']").include?("GW") &&
    !js("document.querySelector(#{"#{sso.("google.com")} [aria-label='Google Workspace']".to_json})").nil?
end
expect("its Continue names the provider") { text(google_continue) == "Continue with Google Workspace" }

into_view.(google_continue)
click google_continue
expect("Continue with Google Workspace turns busy at once and keeps focus") { soon.() { busy.(google_continue) } && focused.(google_continue) }
expect("and it stays busy") { stays.(2.5) { busy.(google_continue) } }
expect("every submit so far was held back by the block itself") { held.().any? && held.().all? }

back = "#{sso.("google.com")} [data-variant='ghost']"
into_view.(back)
click back
expect("Use a different email goes back to the email step, the email kept") do
  soon.() { headings.() == [ "Welcome back" ] && showing.(step.("email")) && value(email) == "ada@google.com" && named.() == "Welcome back" }
end
expect("the busy Continue is ready again") { calm.(google_continue) && attr(google_continue, "aria-disabled").nil? }

# --- any other address: the password step --------------------------------------------

empty_email.()
expect("an empty email disables both buttons again") { disabled.(sign_in) && disabled.(sso_button) }
focus email
type "ada@example.com"
into_view.(sign_in)
click sign_in
expect("ada@example.com then Sign in shows the password step with the email as its subtitle") do
  soon.() { headings.() == [ "Welcome back" ] && showing.(step.("password")) && text("#{step.("password")} [data-community--astryx-template-login-sso-target='address']") == "ada@example.com" }
end
expect("its password shows its label and holds what was typed on the email step") do
  visible?("label[for='login-sso-fallback-password']") && value(fallback) == "hunter2"
end
js("(() => { const input = document.querySelector(#{fallback.to_json}); input.value = ''; input.dispatchEvent(new InputEvent('input', { bubbles: true })); })()")
expect("emptying it empties the email step's too") { value(password) == "" }
expect("no error and no Forgot password link yet") { clear.() }

into_view.(password_sign_in)
click password_sign_in
expect("Sign in with nothing typed shows the failure and the Forgot link") { soon.() { failed.() } }
expect("the failed field, its glyph included, stays inside the card's column (at a phone's width too)") do
  js("document.querySelector(#{"#{field} [data-slot='astryx-component-text-input-box']".to_json}).getBoundingClientRect().right <= document.querySelector(#{password_sign_in.to_json}).getBoundingClientRect().right + 0.5")
end
expect("an empty password is held back by the block itself, never busy") { held.().last == true && calm.(password_sign_in) }

focus fallback
type "x"
expect("typing in the password takes the error and the link away") { soon.() { clear.() } }
into_view.(password_sign_in)
click password_sign_in
expect("filled, Sign in turns busy at once with no error, keeping its Tab stop") { soon.() { busy.(password_sign_in) } && clear.() }
expect("the demo holds the post back") { held.().last == true }
expect("after about two seconds Sign in is ready again and the failure shows") { soon.(4) { failed.() && calm.(password_sign_in) } }

back = "#{step.("password")} [data-variant='ghost']"
into_view.(back)
click back
expect("Use a different email clears the failure and keeps the email") do
  soon.() { showing.(step.("email")) && clear.() && value(email) == "ada@example.com" }
end

# --- Enter in the email continues --------------------------------------------------------

focus email
press "Enter"
expect("Enter in the email continues to the password step") { soon.() { showing.(step.("password")) && headings.() == [ "Welcome back" ] } }
expect("the password step comes back with no failure") { clear.() }
click "#{step.("password")} [data-variant='ghost']"
empty_email.()
focus email
type "Grace@Okta.COM"
press "Enter"
expect("a domain is matched lower-cased: Enter goes to Okta's step") { soon.() { headings.() == [ "Sign in with Okta" ] } }
expect("nothing was ever posted") { held.().all? }
