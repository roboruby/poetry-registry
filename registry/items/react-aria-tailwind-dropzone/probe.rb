# frozen_string_literal: true

# The zone takes images. A drag of one outlines and tints it, and Poetry's
# own classes add neither a ring nor padding to that. A drag it refuses
# (here a text file) leaves it as it rests, since the original's zone is no
# drop target then. A dropped image and a pasted one each land as a chip
# under the zone; a pasted text file does not, and is named in the line
# under it. The drags, the drop and the pastes are real events carrying a
# file, handled by Poetry's own file-drop controller. The original's
# keyboard drag session is not carried, so nothing here drives one.
root = '[data-slot="file-input"]'
zone = '[data-slot="file-input-dropzone"]'
control = '[data-slot="file-input-control"]'
chips = %(#{root} [data-slot="file-input-items"] [data-slot="attachment"])
errors = %(#{root} [data-slot="file-input-errors"])
# The zone's outline, fill, border colour, ring and padding. Tailwind's
# shadow-none and ring-0 compute to a list of shadows that are clear or of
# no size, which paint nothing: the ring reads "none" unless some shadow
# has both a colour and a size.
look = lambda do
  js(<<~JS)
    ((style) => {
      const paints = (shadow) => !shadow.includes("rgba(0, 0, 0, 0)") && !/ 0px 0px 0px 0px/.test(shadow.replace(/\\([^)]*\\)/g, ""));
      const ring = style.boxShadow === "none" || !style.boxShadow.split(/,(?![^(]*\\))/).some(paints) ? "none" : style.boxShadow;
      return [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.backgroundColor, style.borderTopColor, ring, style.padding];
    })(getComputedStyle(document.querySelector(#{zone.to_json})))
  JS
end
# A drag event of +kind+ over the zone, carrying one file.
drag = lambda do |kind, file, type|
  js(<<~JS)
    (() => {
      const transfer = new DataTransfer();
      transfer.items.add(new File(["x"], #{file.to_json}, { type: #{type.to_json} }));
      document.querySelector(#{zone.to_json}).dispatchEvent(new DragEvent(#{kind.to_json}, { bubbles: true, cancelable: true, dataTransfer: transfer }));
    })()
  JS
  sleep 0.3
end
# A paste of one file into whatever has focus.
paste = lambda do |file, type|
  js(<<~JS)
    (() => {
      const transfer = new DataTransfer();
      transfer.items.add(new File(["x"], #{file.to_json}, { type: #{type.to_json} }));
      document.activeElement.dispatchEvent(new ClipboardEvent("paste", { bubbles: true, cancelable: true, clipboardData: transfer }));
    })()
  JS
  sleep 0.3
end
dragging = -> { [ attr(root, "data-dragging"), attr(root, "data-drag-reject") ] }

rest = look.call
expect("at rest the zone has no outline, no ring, and the original's 32px of padding") do
  rest[0] == "none" && rest[5] == "none" && rest[6] == "32px"
end

# The keyboard first: the zone's file input is its tab stop, named by the
# prompt, and the focus mark is the original's outline alone, without the
# ring Poetry's zone draws around itself.
press "Tab"
focused = look.call
expect("Tab reaches the zone's file input, which the prompt names") do
  active == "input file-input-control" &&
    js("document.activeElement.labels[0].innerText.replace(/\\s+/g, ' ').trim()") == "Drop or paste images here, or click to browse"
end
expect("and the zone shows the 2px outline set 1px in, with no ring around it") do
  focused[0..2] == %w[solid 2px -1px] && focused[5] == "none" && focused[3] == rest[3]
end
js("document.activeElement.blur()")

drag.call("dragenter", "photo.png", "image/png")
taken = look.call
expect("a drag of an image is taken: the root says dragging, not refused") { dragging.call == [ "", nil ] }
expect("the zone takes the 2px outline set 1px in and a tint, with no ring and no more padding") do
  taken[0..2] == %w[solid 2px -1px] && taken[3] != rest[3] && taken[4] == rest[4] && taken[5] == "none" && taken[6] == "32px"
end
note("the zone's fill at rest and under a drag it takes", [ rest[3], taken[3] ])
drag.call("dragleave", "photo.png", "image/png")
expect("leaving puts the zone back at rest") { dragging.call == [ nil, nil ] && look.call == rest }

drag.call("dragenter", "notes.txt", "text/plain")
expect("a drag of a text file is refused") { dragging.call == [ "", "" ] }
expect("and the refused drag leaves the zone as it rests") { look.call == rest }
drag.call("dragleave", "notes.txt", "text/plain")

drag.call("dragenter", "photo.png", "image/png")
drag.call("drop", "photo.png", "image/png")
expect("a dropped image lands as a chip, and the zone is at rest again") do
  count(chips) == 1 && text(chips).include?("photo.png") && dragging.call == [ nil, nil ] && look.call == rest
end

# The original's zone takes a paste while it holds focus; so does this one,
# through paste: true. Its file input is the zone's tab stop.
focus control
paste.call("pasted.png", "image/png")
expect("an image pasted while focus is in the zone lands as a second chip") do
  count(chips) == 2 && text(chips, nth: 1).include?("pasted.png")
end
paste.call("pasted.txt", "text/plain")
expect("a pasted text file does not land, and the line under the zone names it") do
  count(chips) == 2 && visible?(errors) && text(errors).include?("pasted.txt")
end
expect("the form holds the two images and nothing else") do
  js(%(Array.from(document.querySelector(#{control.to_json}).files).map((file) => file.name))) == %w[photo.png pasted.png]
end
