# frozen_string_literal: true

# The composer is a dropzone: files dragged over it dash its border in the
# ring colour on an accent wash, leaving takes that off, and files dropped
# there join its file input, which sends them with the message.
shell = '#eve-complete [data-slot="assistant-ui-eve-chat-composer-shell"]'
drag = lambda do |type, names|
  js(<<~JS)
    (() => {
      const transfer = new DataTransfer()
      const names = #{names.to_json}
      names.forEach((name) => transfer.items.add(new File(["sample"], name, { type: "text/plain" })))
      const event = new DragEvent(#{type.to_json}, { bubbles: true, cancelable: true, dataTransfer: transfer })
      document.querySelector(#{shell.to_json}).dispatchEvent(event)
      return event.defaultPrevented
    })()
  JS
end
dragging = -> { attr(shell, "data-dragging") }
look = ->(property) { js(%(getComputedStyle(document.querySelector(#{shell.to_json}))[#{property.to_json}])) }
files = -> { js(%(Array.from(document.querySelector(#{shell.to_json}).querySelector('input[type="file"]').files).map((file) => file.name))) }

expect("the composer is not a dropzone at rest") { dragging.call.nil? && look.call("borderTopStyle") == "solid" }
expect("a file dragged in is accepted") { drag.call("dragenter", [ "notes.txt" ]) }
expect("and marks the composer as dragging") { dragging.call == "true" }
wait 0.3 # the border colour eases over 150 ms
expect("its border turns dashed") { look.call("borderTopStyle") == "dashed" }
expect("in the ring colour") do
  look.call("borderTopColor") == js(%((() => { const probe = document.createElement("span"); probe.style.color = "var(--ring)";
    document.body.append(probe); const colour = getComputedStyle(probe).color; probe.remove(); return colour })()))
end
js(%(void document.querySelector(#{shell.to_json}).scrollIntoView({ block: "center" })))
shot "dragging"
drag.call("dragleave", [ "notes.txt" ])
expect("leaving takes the dragging look off") { dragging.call.nil? }

drag.call("dragover", [ "notes.txt" ])
expect("a file dropped there is taken") { drag.call("drop", [ "notes.txt" ]) }
expect("drops the dragging look") { dragging.call.nil? }
expect("and goes into the composer's file input") { files.call == [ "notes.txt" ] }
drag.call("drop", [ "plan.txt", "list.txt" ])
expect("a second drop joins the files already there") { files.call == %w[notes.txt plan.txt list.txt] }

expect("a drag with no files is left to the browser") do
  js(<<~JS) == false
    (() => {
      const transfer = new DataTransfer()
      transfer.setData("text/plain", "words")
      const event = new DragEvent("dragover", { bubbles: true, cancelable: true, dataTransfer: transfer })
      document.querySelector(#{shell.to_json}).dispatchEvent(event)
      return event.defaultPrevented
    })()
  JS
end
