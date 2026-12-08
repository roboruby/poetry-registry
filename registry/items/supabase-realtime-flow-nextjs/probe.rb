# frozen_string_literal: true

# The first flow, given a project and a stand-in socket, joins its channel,
# and when the socket drops after the flow has synced it opens a new one
# a second later and joins again, as the original's client does.
js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  window.probeSockets = []
  class StandInSocket {
    constructor(url) {
      this.url = url
      this.readyState = 0
      this.sent = []
      window.probeSockets.push(this)
      setTimeout(() => { this.readyState = 1; this.onopen?.() }, 10)
    }
    send(data) {
      const message = JSON.parse(data)
      this.sent.push(message.event === "broadcast" ? `broadcast:${message.payload.event}` : message.event)
      if (message.event === "phx_join") {
        setTimeout(() => this.onmessage?.({ data: JSON.stringify({ topic: message.topic, event: "phx_reply", ref: message.ref, payload: { status: "ok", response: {} } }) }), 10)
      }
    }
    close() { this.readyState = 3; this.onclose?.({ code: 1000 }) }
    drop() { this.readyState = 3; this.onclose?.({ code: 1006 }) }
  }
  StandInSocket.CONNECTING = 0
  StandInSocket.OPEN = 1
  window.WebSocket = StandInSocket
  const flow = document.querySelector('[data-controller~="community--supabase-realtime-flow-nextjs"]')
  flow.setAttribute("data-community--supabase-realtime-flow-nextjs-url-value", "https://project.supabase.co")
  flow.setAttribute("data-community--supabase-realtime-flow-nextjs-key-value", "publishable-key")
  flow.setAttribute("data-community--supabase-realtime-flow-nextjs-channel-value", "release-flow")
  const parent = flow.parentNode
  const next = flow.nextSibling
  flow.remove()
  parent.insertBefore(flow, next)
JS
wait 1
sockets = -> { js("window.probeSockets.length") }
sent = ->(index) { js("window.probeSockets[#{index}].sent.join(',')") }

expect("the flow joins its channel and asks for the diagram") { sockets.call == 1 && sent.call(0) == "phx_join,broadcast:request" }
expect("and is synced") { attr('[data-controller~="community--supabase-realtime-flow-nextjs"]', "data-status") == "synced" }
js("window.probeSockets[0].drop()")
wait 0.4
expect("a drop opens nothing at once") { sockets.call == 1 }
wait 1.2
expect("a second later a new socket joins again") { sockets.call == 2 && sent.call(1) == "phx_join,broadcast:request" }
expect("and the flow stays synced") { attr('[data-controller~="community--supabase-realtime-flow-nextjs"]', "data-status") == "synced" }
flow = '[data-controller~="community--supabase-realtime-flow-nextjs"]'
js("window.probeSockets[1].drop()")
focus "#{flow} [data-id=\"tests\"]"
press "ArrowRight"
wait 1.6
expect("a node moved while away is sent on rejoining") { sockets.call == 3 && sent.call(2) == "phx_join,broadcast:sync" }
focus "#{flow} [aria-roledescription=\"edge\"]"
press "Delete"
wait 0.3
expect("and a deleted edge is shared as well") { sent.call(2) == "phx_join,broadcast:sync,broadcast:sync" }
