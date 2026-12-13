# frozen_string_literal: true

# The login split at rest shows no error and no Forgot your password link,
# one h1, the form and the sign-up line. Login with both fields empty shows
# the password's error and the link; typing in the password takes both
# away. With both fields filled, Login is busy (the loading look, its width
# held) and after about two seconds the form is replaced by the signed-in
# state with its own h1, and the sign-up line is gone. Typing in the email
# alone leaves a failure in place. Apple shows its demo toast, and a second
# press replaces it. In a narrow card the cover sits above the form; in a
# wide one beside it.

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

block = "[data-slot='astryx-template-login-split']"
email = "#login-split-email"
password = "#login-split-password"
field = "#{block} [data-slot='field']:has(#{password})"
message = "#{field} [data-slot='astryx-component-field-status']"
target = ->(name) { "#{block} [data-community--astryx-template-login-split-target='#{name}']" }
forgot = target.("forgot")
login = target.("login")
failed = -> { count(message) == 1 && text(message).include?("Incorrect password. Try again.") && attr(password, "aria-invalid") == "true" && visible?(forgot) }
clear = -> { count(message).zero? && attr(password, "aria-invalid") != "true" && !visible?(forgot) }
busy = -> { attr(login, "aria-busy") == "true" && !attr(login, "data-loading").nil? && count("#{login} [data-slot='spinner']") == 1 }
width = -> { js("Math.round(document.querySelector(#{login.to_json}).getBoundingClientRect().width)") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
into_view = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }
shown_h1s = -> { js("Array.from(document.querySelectorAll(#{"#{block} h1".to_json})).filter((h) => h.getClientRects().length > 0).map((h) => h.textContent.trim())") }
# The top of each cover copy and of the form, as the page lays them out.
tops = lambda do
  js(<<~JS)
    (() => {
      const rect = (selector) => {
        const element = document.querySelector(selector)
        return element && element.getClientRects().length > 0 ? element.getBoundingClientRect() : null
      }
      const cover = (position) => rect(`#{block} .astryx-template-login-split-cover-${position} img`)
      const form = rect(#{target.("form").to_json})
      return { narrow: cover("narrow") && { top: cover("narrow").top, bottom: cover("narrow").bottom, left: cover("narrow").left },
               wide: cover("wide") && { top: cover("wide").top, left: cover("wide").left },
               form: form && { top: form.top, left: form.left } }
    })()
  JS
end

# A saved demo has no server: hold back any submit the block lets through,
# noting whether the block had already held it back itself.
js(%((() => { window.loginSplitHeld = []; document.querySelector(#{block.to_json}).parentElement.addEventListener("submit", (event) => { window.loginSplitHeld.push(event.defaultPrevented); event.preventDefault(); }); })()))
held = -> { js("window.loginSplitHeld") }

# --- at rest ---------------------------------------------------------------------

expect("the heading is the block's only h1 and names its section") do
  shown_h1s.() == [ "Welcome back" ] && attr(block, "aria-labelledby") == attr("#{block} h1", "id")
end
expect("the fields are named though their labels are hidden") do
  text("label[for='login-split-email']") == "Email" && text("label[for='login-split-password']") == "Password"
end
expect("no error and no Forgot link at rest") { clear.() }
expect("the sign-up line shows at rest") { visible?(target.("signup")) && text(target.("signup")).include?("Sign up") }
expect("the password takes the field's status seam") { attr(field, "data-controller").to_s.include?("community--astryx-component-field") }
expect("Login is ready at rest") { attr(login, "aria-busy").nil? && attr(login, "disabled").nil? }
expect("the cover beside the form shows and the one above it does not at this width") do
  position = tops.()
  position["wide"] && position["narrow"].nil? && position["wide"]["left"] > position["form"]["left"]
end
rest_width = width.()

# --- the narrow card --------------------------------------------------------------
# Narrowing the card's box to 420px: the cover copy above the form shows, the
# one beside it goes, and the cover comes first.

js(%(document.querySelector(#{"#{block} .max-w-250".to_json}).style.maxWidth = "420px"))
expect("in a narrow card the cover sits above the form") do
  soon.() do
    position = tops.()
    position["narrow"] && position["wide"].nil? && position["form"] && position["narrow"]["bottom"] <= position["form"]["top"] + 1 &&
      (position["narrow"]["left"] - position["form"]["left"]).abs < 2
  end
end
js(%(document.querySelector(#{"#{block} .max-w-250".to_json}).style.maxWidth = ""))
expect("widened again, the cover is beside the form") do
  soon.() { position = tops.(); position["wide"] && position["narrow"].nil? }
end

# --- the provider toasts -------------------------------------------------------------

apple = "#{block} [data-astryx-template-login-split-toast='sign-in-apple']"
into_view.(apple)
click apple
expect("Apple shows its demo toast") { soon.() { toasts.().include?("Demo: Apple sign-in would start here") } }
click apple
expect("a second press replaces it") { soon.() { toasts.().count("Demo: Apple sign-in would start here") == 1 } }
google = "#{block} [data-astryx-template-login-split-toast='sign-in-google']"
click google
expect("Google shows its own toast beside it") { soon.() { toasts.().include?("Demo: Google sign-in would start here") } }

# --- an empty form fails at once -----------------------------------------------------

into_view.(login)
click login
expect("Login with both fields empty shows the password's error and the Forgot link") { soon.() { failed.() } }
expect("the link reads Forgot your password?") { text(forgot).include?("Forgot your password?") }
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

# --- both filled: busy, then signed in ----------------------------------------------

focus password
type "hunter2"
expect("typing in the password clears it") { soon.() { clear.() } }
into_view.(login)
click login
expect("with both filled, Login turns busy at once, its width held") { soon.() { busy.() } && width.() == rest_width }
expect("the busy Login shows no error yet and the form is still there") { clear.() && visible?(target.("form")) }
expect("the demo holds the post back") { held.().last == true }
expect("after about two seconds the signed-in state replaces the form") do
  soon.(4) { visible?(target.("success")) && !visible?(target.("form")) }
end
expect("the signed-in state is the only h1, with its words") do
  shown_h1s.() == [ "You're signed in" ] && text(target.("success")).include?("Redirecting to your dashboard…")
end
expect("the sign-up line is gone") { !visible?(target.("signup")) }
expect("the success mark is drawn") { count("#{target.("success")} [data-slot='empty-icon'] svg") == 1 }
