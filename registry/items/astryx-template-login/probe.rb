# frozen_string_literal: true

# At rest the error banner is hidden. Sign in with both fields empty shows it;
# filling both and pressing Sign in takes it away at once and turns the button
# busy (its width held), ready again after about two seconds with no banner.
# Sign in with one field empty shows the banner again.

# Polls until the block holds or the deadline (five seconds unless given) passes.
soon = lambda do |seconds = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "[data-slot='astryx-template-login']"
email = "#login-email"
password = "#login-password"
banner = "#{block} [data-slot='astryx-component-banner']"
wrapper = "#{block} [data-community--astryx-template-login-target='banner']"
submit = "#{block} [data-community--astryx-template-login-target='submit']"
shown = -> { visible?(banner) && text(banner).include?("Please enter both email and password.") }
hidden = -> { !visible?(banner) }
busy = -> { attr(submit, "aria-busy") == "true" && !attr(submit, "data-loading").nil? && count("#{submit} [data-slot='spinner']") == 1 }
width = -> { js("Math.round(document.querySelector(#{submit.to_json}).getBoundingClientRect().width)") }
into_view = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }

# A saved demo has no server: hold back any submit the block lets through.
js(%((() => { window.loginHeld = []; document.querySelector(#{block.to_json}).parentElement.addEventListener("submit", (event) => { window.loginHeld.push(event.defaultPrevented); event.preventDefault(); }); })()))

expect("the heading is the block's h1 and names its section") do
  text("#{block} h1") == "Sign in" && attr(block, "aria-labelledby") == attr("#{block} h1", "id")
end
expect("both fields have visible labels") do
  text("label[for='login-email']") == "Email" && text("label[for='login-password']") == "Password" &&
    visible?("label[for='login-email']") && visible?("label[for='login-password']")
end
expect("the fields take their placeholders and types") do
  attr(email, "placeholder") == "you@example.com" && attr(email, "type") == "email" &&
    attr(password, "placeholder") == "Enter your password" && attr(password, "type") == "password"
end
expect("no banner at rest") { hidden.() }
expect("the banner is not an alert, as the original's") { count("#{wrapper} [role='alert']").zero? }
expect("Sign in is ready at rest") { attr(submit, "aria-busy").nil? && attr(submit, "disabled").nil? }
rest_width = width.()

into_view.(submit)
click submit
expect("Sign in with both fields empty shows the banner") { soon.() { shown.() } }
expect("an empty form is never busy") { !busy.() }

focus email
type "ada@example.com"
click submit
expect("Sign in with the password empty shows the banner again") { soon.() { shown.() && !busy.() } }

focus password
type "hunter2"
into_view.(submit)
click submit
expect("with both filled the banner goes at once and Sign in is busy, its width held") do
  soon.() { hidden.() && busy.() } && width.() == rest_width
end
expect("the demo holds the post back") { js("window.loginHeld").last == true }
expect("after about two seconds Sign in is ready again with no banner") do
  soon.(4) { !busy.() && hidden.() && attr(submit, "disabled").nil? }
end
expect("the busy look is taken away whole") { count("#{submit} [data-slot='spinner']").zero? && attr(submit, "data-loading").nil? }

focus email
js("void document.querySelector(#{email.to_json}).select()")
press "Backspace"
into_view.(submit)
click submit
expect("Sign in with the email emptied shows the banner again") { soon.() { shown.() } }
