# frozen_string_literal: true

# A server card's polite status region speaks when the card comes back from
# the host changed, as the original's ServerAnnouncement does: a new error
# as "Error: <message>", else a new status as its label, cleared after a
# second. The first render says nothing. The next renders are built here
# the way the server writes them and swapped in as a Turbo Stream replace
# of the card would.
card = "#mcp_server_github"
region = '[data-slot="assistant-ui-mcp-config-announcement"]'
said = -> { js(%(document.querySelector('#{card} #{region}').textContent)) }
replace = lambda do |state, status, error = nil|
  js(<<~JS)
    (() => {
      const old = document.querySelector('#{card}')
      const next = old.cloneNode(true)
      next.dataset.connectionState = #{state.to_json}
      const region = next.querySelector('#{region}')
      region.textContent = ""
      region.dataset.status = #{status.to_json}
      #{error ? "region.dataset.error = #{error.to_json}" : "delete region.dataset.error"}
      old.replaceWith(next)
    })()
  JS
end

expect("the first render announces nothing") { js(%([...document.querySelectorAll('#{region}')].every((element) => element.textContent === ""))) }

replace.call("connecting", "Connecting…")
wait 0.2
expect("a card back with a new status announces its label") { said.call == "Connecting…" }
wait 1.2
expect("and clears it after a second") { said.call == "" }

replace.call("error", "Error", "Error: 401 Unauthorized")
wait 0.2
expect("a card back with a new error announces the error") { said.call == "Error: 401 Unauthorized" }

replace.call("error", "Error", "Error: 401 Unauthorized")
wait 0.2
expect("the same card back unchanged says nothing new") { said.call == "" }
