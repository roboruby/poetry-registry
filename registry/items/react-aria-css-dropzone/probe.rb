# frozen_string_literal: true

# The original's zone is its text alone, outlined and tinted while a drag
# it takes is over it. A drag it refuses (here a file that is not an
# image) leaves it as it rests, since the original's zone is no drop
# target then. The drags are real drag events carrying a file, handled by
# Poetry's own file-drop controller.
zone = '[data-slot="file-input-dropzone"]'
look = -> { js(%(((style) => [style.outlineStyle, style.backgroundColor, style.borderTopColor])(getComputedStyle(document.querySelector(#{zone.to_json}))))) }
drag = lambda do |kind, file, type|
  js(<<~JS)
    (() => {
      const transfer = new DataTransfer();
      transfer.items.add(new File(["x"], #{file.to_json}, { type: #{type.to_json} }));
      document.querySelector(#{zone.to_json}).dispatchEvent(new DragEvent(#{kind.to_json}, { bubbles: true, cancelable: true, dataTransfer: transfer }));
    })()
  JS
  sleep 0.2
end

rest = look.call
expect("the zone shows no upload icon, only its text") { count("#{zone} svg").zero? && text(zone) == "Drop images here or click to browse" }
expect("at rest it has no outline") { rest[0] == "none" }

drag.call("dragenter", "photo.png", "image/png")
taken = look.call
expect("a drag of an image is taken: the root says dragging, not refused") do
  attr('[data-slot="file-input"]', "data-dragging") == "" && attr('[data-slot="file-input"]', "data-drag-reject").nil?
end
expect("the zone it is over takes the outline and the highlight") { taken[0] == "solid" && taken[1] != rest[1] }
drag.call("dragleave", "photo.png", "image/png")
expect("leaving puts the zone back at rest") { look.call == rest }

drag.call("dragenter", "notes.txt", "text/plain")
expect("a drag of a text file is refused") { attr('[data-slot="file-input"]', "data-drag-reject") == "" }
expect("and the refused drag leaves the zone as it rests") { look.call == rest }
drag.call("dragleave", "notes.txt", "text/plain")
