# frozen_string_literal: true

# The login card at rest shows no error and no Forgot password link. Login
# with both fields empty shows the password's error and the link; typing in
# the password takes both away. With both fields filled, Login is busy (the
# loading look, its width held) and the failure comes back after about two
# seconds. Typing in the email alone leaves a failure in place. Apple shows
# its demo toast, and a second press replaces it.

# Polls until the block holds or the deadline (five seconds unless given) passes.
soon = lambda do |seconds = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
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

block = "[data-slot='astryx-template-login-card']"
email = "#login-card-email"
password = "#login-card-password"
field = "#{block} [data-slot='field']:has(#{password})"
message = "#{field} [data-slot='astryx-component-field-status']"
forgot = "#{block} [data-community--astryx-template-login-card-target='forgot']"
login = "#{block} [data-community--astryx-template-login-card-target='login']"
failed = -> { count(message) == 1 && text(message).include?("Incorrect password. Try again.") && attr(password, "aria-invalid") == "true" && visible?(forgot) }
clear = -> { count(message).zero? && attr(password, "aria-invalid") != "true" && !visible?(forgot) }
busy = -> { attr(login, "aria-busy") == "true" && !attr(login, "data-loading").nil? && count("#{login} [data-slot='spinner']") == 1 }
width = -> { js("Math.round(document.querySelector(#{login.to_json}).getBoundingClientRect().width)") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
into_view = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }

# A saved demo has no server: hold back any submit the block lets through,
# noting whether the block had already held it back itself.
js(%((() => { window.loginCardHeld = []; document.querySelector(#{block.to_json}).parentElement.addEventListener("submit", (event) => { window.loginCardHeld.push(event.defaultPrevented); event.preventDefault(); }); })()))
held = -> { js("window.loginCardHeld") }

# --- at rest ---------------------------------------------------------------------

expect("the heading is the block's h1 and names its section") do
  text("#{block} h1") == "Welcome back" && attr(block, "aria-labelledby") == attr("#{block} h1", "id")
end
expect("the fields are named though their labels are hidden") do
  text("label[for='login-card-email']") == "Email" && text("label[for='login-card-password']") == "Password"
end
expect("no error and no Forgot password link at rest") { clear.() }
expect("the password takes the field's status seam") { attr(field, "data-controller").to_s.include?("community--astryx-component-field") }
expect("Login is ready at rest") { attr(login, "aria-busy").nil? && attr(login, "disabled").nil? }
rest_width = width.()

# --- an empty form fails at once -----------------------------------------------------

into_view.(login)
click login
expect("Login with both fields empty shows the password's error and the Forgot link") { soon.() { failed.() } }
expect("an empty form is held back by the block itself, never busy") { held.() == [ true ] && !busy.() }

focus password
type "x"
expect("typing in the password takes the error and the link away") { soon.() { clear.() } }

# --- an email alone does not clear a failure --------------------------------------

press "Backspace"
into_view.(login)
click login
expect("Login with the password empty fails again") { soon.() { failed.() } }
focus email
type "ada@example.com"
expect("typing in the email alone leaves the failure in place") { stays.() { failed.() } }

# --- both filled: busy, then the failure --------------------------------------------

focus password
type "hunter2"
expect("typing in the password clears it") { soon.() { clear.() } }
into_view.(login)
click login
expect("with both filled, Login turns busy at once, its width held") { soon.() { busy.() } && width.() == rest_width }
expect("the busy Login shows no error yet") { clear.() }
expect("the demo holds the post back") { held.().last == true }
expect("after about two seconds Login is ready again and the failure shows") do
  soon.(4) { failed.() && !busy.() && attr(login, "disabled").nil? }
end
expect("the busy look is taken away whole") { count("#{login} [data-slot='spinner']").zero? && attr(login, "data-loading").nil? }

# --- the provider toasts -------------------------------------------------------------

apple = "#{block} [data-astryx-template-login-card-toast='sign-in-apple']"
into_view.(apple)
click apple
expect("Apple shows its demo toast") { soon.() { toasts.().include?("Demo: Apple sign-in would start here") } }
click apple
expect("a second press replaces it") { soon.() { toasts.().count("Demo: Apple sign-in would start here") == 1 } }
google = "#{block} [data-astryx-template-login-card-toast='sign-in-google']"
click google
expect("Google shows its own toast beside it") { soon.() { toasts.().include?("Demo: Google sign-in would start here") } }
