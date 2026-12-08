# frozen_string_literal: true

# Files dragged over the bar tint it, as the original's ComposerBar does
# with dragActive; a text drag leaves it alone; leaving clears the tint, and
# a drop hands the files to the host as an event.
bar = '[data-slot="assistant-ui-elements-composer-bar"]'
drag = lambda do |type, files: true|
  js(<<~JS)
    (() => {
      const bar = document.querySelector('#{bar}')
      const transfer = new DataTransfer()
      if (#{files}) transfer.items.add(new File(["# Notes"], "notes.md", { type: "text/markdown" }))
      else transfer.setData("text/plain", "a few words")
      const target = bar.querySelector('input[type="text"]') || bar
      target.dispatchEvent(new DragEvent("#{type}", { dataTransfer: transfer, bubbles: true, cancelable: true }))
    })()
  JS
end
tinted = -> { js(%(document.querySelector('#{bar}').hasAttribute("data-drag-active"))) }
background = -> { js(%(getComputedStyle(document.querySelector('#{bar}')).backgroundColor)) }

resting = background.call
drag.call("dragenter", files: false)
expect("a text drag leaves the bar as it is") { !tinted.call }
drag.call("dragenter")
drag.call("dragover")
wait 0.3
expect("a file drag over the bar marks it drag-active") { tinted.call }
expect("and tints it") { background.call != resting }
js(%(void document.querySelector('#{bar}').dispatchEvent(new DragEvent("dragleave", { bubbles: true, relatedTarget: document.body }))))
wait 0.3
expect("leaving the bar clears the tint") { !tinted.call && background.call == resting }

js(%(document.addEventListener("community--assistant-ui-elements-composer:drop", (event) => { window.dropped = event.detail.files.map((file) => file.name) })))
drag.call("dragenter")
drag.call("drop")
expect("a drop dispatches the files to the host") { js("window.dropped") == [ "notes.md" ] }
expect("and clears the tint") { !tinted.call }
