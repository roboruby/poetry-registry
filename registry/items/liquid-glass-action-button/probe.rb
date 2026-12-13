# frozen_string_literal: true

# The Deploy button is Poetry's button and a glass host. With motion on, its arrow droplet is
# apart at rest; a press melts it in, shows Deploying while a promise given to waitUntil runs and
# Deployed once it settles, and stays merged; a second press does nothing; Start over splits the
# droplet off again and brings the first label back. With no promise a press succeeds at once.
# Nothing here reads the sweep's frames: only that pressing it threw nothing.
deploy = "#glass-action-deploy"
droplet = "data-community--liquid-glass-liquid-glass-droplet-value"

js(%((() => { window.__actions = 0; window.__errors = []; window.addEventListener("error", (e) => window.__errors.push(e.message)); window.addEventListener("unhandledrejection", (e) => window.__errors.push(String(e.reason))) })()))

within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
state = -> { attr(deploy, "data-state") }
said = -> { js(%(document.querySelector("#{deploy} [role='status']").textContent)) }
shown = -> { js(%((() => { const words = document.querySelector("#{deploy} [data-slot='liquid-glass-action-button-words']"); const letters = Array.from(words.querySelectorAll("[data-liquid-glass-letter]")).map((el) => el.textContent).join(""); return letters || words.textContent.trim() })())) }

expect("the button is Poetry's, a glass host with both controllers") do
  js(%(document.querySelector("#{deploy}").classList.contains("cn-button"))) &&
    attr(deploy, "data-controller").split == %w[community--liquid-glass-liquid-glass community--liquid-glass-action-button]
end
expect("idle: the droplet is apart, the droplet's arrow shows, nothing is busy") do
  within.call(6) { attr(deploy, droplet) == "apart" } && state.call == "idle" &&
    attr(deploy, "aria-busy") != "true" && attr(deploy, "aria-disabled").nil? &&
    js(%(document.querySelector("#{deploy} [data-for='idle']").hidden)) == false
end
expect("the glass draws (marked ready) and the droplet's own element is a direct child of the button") do
  within.call(8) { js(%(document.querySelector("#{deploy}").hasAttribute("data-liquid-glass-ready"))) } &&
    js(%(document.querySelector("#{deploy} > [data-liquid-glass-drop]") !== null))
end

# With a promise: Deploying until it resolves.
js(<<~JS)
  (() => {
  window.__release = null
  document.querySelector("#{deploy}").addEventListener("community--liquid-glass-action-button:action", (event) => {
    window.__actions++
    if (window.__hold) event.detail.waitUntil(new Promise((resolve) => { window.__release = resolve }))
  })
  window.__hold = true
  })()
JS
click deploy
expect("pressed with a promise: merged, busy, and Deploying") do
  within.call(5) { state.call == "pending" } && attr(deploy, droplet) == "merged" && attr(deploy, "aria-busy") == "true" &&
    attr(deploy, "aria-disabled") == "true" && within.call(3) { shown.call == "Deploying" } && said.call == "Deploying"
end
click deploy
wait 0.3
expect("a press while pending does nothing") { js("window.__actions") == 1 && state.call == "pending" }
wait 0.5
expect("it is still pending while the promise is open") { state.call == "pending" && shown.call == "Deploying" }
js("window.__release()")
expect("settled: Deployed, still merged, the check shows") do
  within.call(5) { state.call == "success" } && within.call(3) { shown.call == "Deployed" } && attr(deploy, droplet) == "merged" &&
    js(%(document.querySelector("#{deploy} [data-for='success']").hidden)) == false && said.call == "Deployed"
end
click deploy
wait 0.3
expect("a press once done does nothing") { js("window.__actions") == 1 && state.call == "success" }
shot "deployed"

click "#glass-action-start-over"
expect("Start over splits the droplet off again and brings the first label back") do
  within.call(5) { state.call == "idle" } && within.call(5) { attr(deploy, droplet) == "apart" } &&
    within.call(3) { shown.call == "Deploy to production" } && attr(deploy, "aria-disabled").nil? &&
    js(%(document.querySelector("#{deploy} [data-for='idle']").hidden)) == false
end

# With no promise: it succeeds at once, then resets by keyboard.
js("window.__hold = false")
focus deploy
press "Enter"
expect("Enter with no promise succeeds at once: Deployed") do
  within.call(5) { state.call == "success" } && within.call(3) { shown.call == "Deployed" } && js("window.__actions") == 2
end
click "#glass-action-start-over"
expect("Start over again: idle") { within.call(5) { state.call == "idle" } && within.call(3) { shown.call == "Deploy to production" } }

# A rejection goes back to rest and says so on :error.
js(<<~JS)
  (() => {
  window.__failure = null
  const button = document.querySelector("#{deploy}")
  button.addEventListener("community--liquid-glass-action-button:error", (event) => { window.__failure = String(event.detail.error) })
  window.__reject = true
  button.addEventListener("community--liquid-glass-action-button:action", (event) => {
    if (window.__reject) event.detail.waitUntil(Promise.reject(new Error("Offline")))
  })
  })()
JS
click deploy
expect("a rejected promise returns to rest with the droplet apart, and :error carries the reason") do
  within.call(5) { !js("window.__failure").nil? } && within.call(5) { state.call == "idle" } &&
    within.call(5) { attr(deploy, droplet) == "apart" } && js("window.__failure").include?("Offline")
end
js("window.__reject = false")
note("errors", js("JSON.stringify(window.__errors)"))
expect("pressing the sweep button threw nothing") { js("window.__errors").empty? }
