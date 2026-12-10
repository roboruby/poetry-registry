# frozen_string_literal: true

# The rim brightens on hover and on focus; Enter and Space on the zone open
# the picker; files dragged over it mark it until as many leaves as enters;
# a pick shows the success state with the file's name and glyph and returns
# to rest after its time; a drop of two files names both and puts them in
# the input; a disabled zone ignores a drag and a drop; an upload row's
# remove button takes the row away. Files are built in the page.
uploads = "#halo-dropzone-uploads"
previews = "#halo-dropzone-previews"
closed = "#halo-dropzone-closed"
zone = ->(root) { "#{root} > [data-slot='cult-ui-halo-dropzone-zone']" }
glow = lambda do |root|
  js(%{parseFloat(getComputedStyle(document.querySelector("#{root} [data-slot='cult-ui-halo-dropzone-glow']")).opacity)})
end
state = ->(root) { attr(root, "data-state") }
dragging = ->(root) { js(%{document.querySelector("#{root}").hasAttribute("data-dragging")}) }
input_files = ->(root) { js(%{Array.from(document.querySelector("#{root}-input").files, (file) => file.name)}) }

# A one-pixel PNG, so an image's preview really loads.
js(<<~JS.tr("\n", " "))
  (window.haloPixel = Uint8Array.from(atob("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg=="), (c) => c.charCodeAt(0)),
   window.haloFiles = (...specs) => { const transfer = new DataTransfer();
     for (const [name, type] of specs) transfer.items.add(new File([type.startsWith("image/") ? haloPixel : "x"], name, { type }));
     return transfer; },
   window.haloDrag = (selector, type, transfer) => document.querySelector(selector).dispatchEvent(
     new DragEvent(type, { bubbles: true, cancelable: true, dataTransfer: transfer || new DataTransfer() })),
   window.haloSent = [],
   document.addEventListener("community--cult-ui-halo-dropzone:files", (event) => haloSent.push(event.detail.files.map((file) => file.name))),
   true)
JS

resting = glow.call(uploads)
note("the rim at rest", resting)
expect("the rim rests at 0.72 of full, dimmed to 0.82 of that under reduced motion") { (resting - 0.5904).abs < 0.01 }
hover zone.call(uploads)
wait 0.5
expect("hovering the zone brightens its rim") { glow.call(uploads) > resting + 0.1 }
hover text: "Animated dropzone"
wait 0.5
expect("the rim settles when the pointer leaves") { (glow.call(uploads) - resting).abs < 0.01 }
focus zone.call(uploads)
wait 0.5
expect("focus on the zone brightens its rim with the pointer elsewhere") { glow.call(uploads) > resting + 0.1 }

js(%{(window.haloClicks = 0, document.querySelector("#{uploads}-input").addEventListener("click", (event) => { haloClicks += 1; event.preventDefault(); }), true)})
press "Enter"
expect("Enter on the focused zone clicks the file input") { js("haloClicks") == 1 }
press " "
expect("and so does Space") { js("haloClicks") == 2 }
js("(document.activeElement.blur(), true)")
wait 0.5

js(%{haloDrag("#{zone.call(uploads)}", "dragenter")})
expect("files dragged over the zone mark it as dragging") { dragging.call(uploads) }
wait 0.5
expect("and brighten its rim") { glow.call(uploads) > resting + 0.1 }
js(%{haloDrag("#{uploads} [data-slot='cult-ui-halo-dropzone-surface']", "dragenter")})
js(%{haloDrag("#{zone.call(uploads)}", "dragleave")})
expect("crossing into a child and leaving the zone once keeps it dragging") { dragging.call(uploads) }
js(%{haloDrag("#{uploads} [data-slot='cult-ui-halo-dropzone-surface']", "dragleave")})
expect("the second leave clears it") { !dragging.call(uploads) }

js(%{(() => { const input = document.querySelector("#{previews}-input"); input.files = haloFiles(["report.pdf", "application/pdf"]).files;
      input.dispatchEvent(new Event("change", { bubbles: true })); return true; })()})
expect("a pick shows the success state") { state.call(previews) == "success" && visible?(text: "Upload complete") }
expect("with a thumbnail named for the file") { text("#{previews} [data-slot='cult-ui-halo-dropzone-thumbnail-caption']") == "report.pdf" }
expect("holding the PDF glyph") { count("#{previews} [data-slot='cult-ui-halo-dropzone-glyph-well'][data-kind='pdf'] svg") == 1 }
expect("and the zone's name gives the file") { attr(zone.call(previews), "aria-label") == "Upload complete: report.pdf" }
expect("the pick dispatched the files event") { js("haloSent.at(-1)") == [ "report.pdf" ] }
wait 1.7
expect("after its 1.5 seconds the zone is at rest again") { state.call(previews) == "idle" && visible?(text: "Drop files to preview them") }
expect("its thumbnails gone and its name back") do
  count("#{previews} [data-slot='cult-ui-halo-dropzone-thumbnail']").zero? && attr(zone.call(previews), "aria-label") == "Drop files to preview them"
end
expect("while the picked file stays in the input for the form") { input_files.call(previews) == [ "report.pdf" ] }

js(%{haloDrag("#{zone.call(previews)}", "drop", haloFiles(["photo.png", "image/png"], ["q1.xlsx", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"], ["q2.xlsx", ""]))})
wait 0.3
expect("an image shows its own preview") { js(%{(() => { const image = document.querySelector("#{previews} [data-slot='cult-ui-halo-dropzone-thumbnail-image']"); return !!image && image.src.startsWith("blob:") && image.complete && image.naturalWidth === 1; })()}) }
expect("two spreadsheets each show the Excel glyph") { count("#{previews} [data-slot='cult-ui-halo-dropzone-glyph-well'][data-kind='sheet'] svg") == 2 }
expect("with no id on the page twice") { js("(() => { const ids = Array.from(document.querySelectorAll('[id]'), (node) => node.id); return ids.length === new Set(ids).size; })()") }
expect("and every gradient they name is on the page") do
  js(%{Array.from(document.querySelectorAll("#{previews} [fill^='url(#']")).every((node) => document.getElementById(node.getAttribute("fill").slice(5, -1)))})
end

js(%{haloDrag("#{zone.call(uploads)}", "dragenter")})
js(%{haloDrag("#{zone.call(uploads)}", "drop", haloFiles(["report.pdf", "application/pdf"], ["photo.png", "image/png"]))})
expect("a drop of two files names both in the zone") { attr(zone.call(uploads), "aria-label") == "Upload complete: 2 files: report.pdf, photo.png" }
expect("ends the drag") { !dragging.call(uploads) }
expect("and puts them in the input, so the form sends them") { input_files.call(uploads) == %w[report.pdf photo.png] }
expect("the success state shows without thumbnails when they are off") do
  visible?("#{uploads} [data-slot='cult-ui-halo-dropzone-success']") && count("#{uploads} [data-slot='cult-ui-halo-dropzone-thumbnail']").zero?
end
wait 0.5
expect("and keeps the rim bright with the pointer and focus elsewhere") { glow.call(uploads) > resting + 0.1 }

js(%{haloDrag("#{zone.call(closed)}", "dragenter")})
expect("a disabled zone does not mark a drag") { !dragging.call(closed) }
js(%{haloDrag("#{zone.call(closed)}", "drop", haloFiles(["report.pdf", "application/pdf"]))})
expect("and ignores a drop") { state.call(closed).nil? && input_files.call(closed).empty? }
expect("it is out of the tab order") { attr(zone.call(closed), "tabindex") == "-1" && attr(zone.call(closed), "aria-disabled") == "true" }

js(%{(window.haloRemoved = null, document.addEventListener("community--cult-ui-halo-dropzone:remove", (event) => { haloRemoved = event.detail.name; }), true)})
click '[aria-label="Remove q3-forecast.xlsx"]'
expect("a row's remove button dispatches remove with the file's name") { js("haloRemoved") == "q3-forecast.xlsx" }
expect("and takes the row away") { count("#{uploads} [data-slot='cult-ui-halo-dropzone-upload']") == 2 }

expect("under reduced motion the light along the rim is not drawn") do
  js(%{Array.from(document.querySelectorAll('[data-slot="cult-ui-halo-dropzone-trail"]')).every((trail) => getComputedStyle(trail).display === "none")})
end
expect("and the blobs hold still") do
  js(%{getComputedStyle(document.querySelector('[data-slot="cult-ui-halo-dropzone-blob-primary"]')).animationName}) == "none"
end
