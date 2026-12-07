# frozen_string_literal: true

# A message fades in once. Motion is reduced in this run, which stops the
# fade, so a stylesheet gives it back, slowed to 30 s so a fade still
# running can be told from one finished. Then a real Turbo Stream replaces
# the last bubble and appends a new one: the replaced bubble stands still
# at rest, and only the new one fades in.
states = ->(id) { js(%(document.getElementById(#{id.to_json}).getAnimations().map((animation) => animation.playState))) }
opacity = ->(id) { js(%(getComputedStyle(document.getElementById(#{id.to_json})).opacity)).to_f }
stream = lambda do |action, target, html|
  js(<<~JS)
    (() => {
      const stream = document.createElement("turbo-stream")
      stream.setAttribute("action", #{action.to_json})
      stream.setAttribute("targets", #{target.to_json})
      const template = document.createElement("template")
      template.innerHTML = #{html.to_json}
      stream.append(template)
      document.body.append(stream)
    })()
  JS
  wait 0.5
end
bubble = lambda do |id, text|
  %(<div id="#{id}" class="#{js(%(document.getElementById("message_cp3").className))}" data-role="user" data-status="complete" ) +
    %(data-slot="assistant-ui-elements-chat-panel-message">#{text}</div>)
end

js(<<~JS)
  (() => {
    const sheet = new CSSStyleSheet()
    sheet.replaceSync(".community-assistant-ui-elements-chat-panel-fade { animation: community-assistant-ui-elements-chat-panel-fade 30s ease-out both !important; }")
    document.adoptedStyleSheets = [...document.adoptedStyleSheets, sheet]
  })()
JS
wait 0.2
expect("with the fade back, a bubble on the page fades in") { states.call("message_cp3") == [ "running" ] }

replaced = bubble.call("message_cp3", "Which fix matters most for the release?")
stream.call("replace", "#message_cp3", replaced)
expect("a Turbo Stream replaced the bubble") { text("#message_cp3") == "Which fix matters most for the release?" }
expect("the replaced bubble's fade is finished, not played again") { states.call("message_cp3") == [ "finished" ] }
expect("so it shows at full opacity at once") { opacity.call("message_cp3") == 1 }

stream.call("append", '#chat_panel_1 [data-slot="assistant-ui-elements-chat-panel-messages"]',
            bubble.call("message_cp4", "And the settings page?"))
expect("a bubble new to the page still fades in") { states.call("message_cp4") == [ "running" ] && opacity.call("message_cp4") < 1 }
