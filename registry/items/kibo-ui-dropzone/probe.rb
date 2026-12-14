# frozen_string_literal: true

# The photos dropzone (images from 1 KB to 10 MB, ten at most): a file too
# small, one of the wrong type and eleven at once are refused with the
# original's words and leave the empty state; files chosen in the input or
# dropped are listed, said with drop, and held by the input; a drag rings
# the button. Enter and Space open the picker. The cover dropzone shows its
# image, the disabled one takes no click and no drop. Every state that
# follows an event is polled until it holds.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
file = ->(name, size, type) { %(new File([new Uint8Array(#{size})], #{name.to_json}, { type: #{type.to_json} })) }
# A 1x1 PNG, so the preview has a picture to decode.
pixel = %(new File([Uint8Array.from(atob("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=="), (c) => c.charCodeAt(0))], "cover.png", { type: "image/png" }))
choose = lambda do |zone, files|
  js(%((() => { const input = document.querySelector('#{zone} input[type="file"]'); const transfer = new DataTransfer();
    [#{files.join(", ")}].forEach((file) => transfer.items.add(file)); input.files = transfer.files;
    input.dispatchEvent(new Event("change", { bubbles: true })); return true; })()))
end
drag = lambda do |zone, type, files = []|
  js(%((() => { const transfer = new DataTransfer(); [#{files.join(", ")}].forEach((file) => transfer.items.add(file));
    if (!transfer.items.length) transfer.items.add(#{file.("drag.png", 10, "image/png")});
    document.querySelector('#{zone} [data-slot="kibo-ui-dropzone-surface"]')
      .dispatchEvent(new DragEvent(#{type.to_json}, { bubbles: true, cancelable: true, dataTransfer: transfer })); return true; })()))
end
shown = ->(zone, part) { js(%(!document.querySelector('#{zone} [data-slot="kibo-ui-dropzone-#{part}"]').hidden)) }
names = ->(zone) { js(%(document.querySelector('#{zone} [data-slot="kibo-ui-dropzone-names"]').textContent)) }
held = ->(zone) { js(%(Array.from(document.querySelector('#{zone} input[type="file"]').files).map((file) => file.name))) }
drops = -> { js("window.kiboDrops") }
errors = -> { js("window.kiboErrors") }

js(%((() => { window.kiboDrops = []; window.kiboErrors = [];
  document.addEventListener("community--kibo-ui-dropzone:drop", (event) => window.kiboDrops.push([event.target.id, event.detail.files.map((file) => file.name)]));
  document.addEventListener("community--kibo-ui-dropzone:error", (event) => window.kiboErrors.push([event.target.id, event.detail.message]));
  return true; })()))

photos = "#kibo-ui-dropzone-photos"
expect("the empty state says what it takes") do
  text(photos) == "Upload files Drag and drop or click to upload Accepts image/* between 1.00KB and 10.00MB."
end
expect("the input is named, takes images and several files, and has a name of its own") do
  input = %(#{photos} input[type="file"])
  attr(input, "name") == "photos[]" && attr(input, "accept") == "image/*" && !attr(input, "multiple").nil? &&
    attr(input, "aria-label") == "Upload files"
end

choose.(photos, [ file.("tiny.png", 500, "image/png") ])
expect("a file under 1 KB raises error with the original's words") do
  soon.call { errors.call.last == [ "kibo-ui-dropzone-photos", "File is smaller than 1024 bytes" ] }
end
expect("and keeps the empty state, the input emptied again") do
  shown.(photos, "empty") && !shown.(photos, "content") && held.(photos).empty? && drops.call.empty?
end
choose.(photos, [ file.("notes.txt", 2048, "text/plain") ])
expect("a text file is refused for its type") { soon.call { errors.call.last&.last == "File type must be image/*" } }
choose.(photos, Array.new(11) { file.("photo-#{_1}.png", 2048, "image/png") })
expect("eleven images are too many") { soon.call { errors.call.last&.last == "Too many files" } }
choose.(photos, [ file.("huge.png", 10 * 1024 * 1024 + 1, "image/png") ])
expect("a file over 10 MB is too large") { soon.call { errors.call.last&.last == "File is larger than 10485760 bytes" } }
expect("and still nothing is shown") { shown.(photos, "empty") && drops.call.empty? }

choose.(photos, [ file.("receipt.png", 2048, "image/png") ])
expect("one image is taken: drop says it") { soon.call { drops.call.last == [ "kibo-ui-dropzone-photos", [ "receipt.png" ] ] } }
expect("and the button shows its name with the replace prompt") do
  soon.call { !shown.(photos, "empty") && shown.(photos, "content") && text(photos) == "receipt.png Drag and drop or click to replace" }
end

choose.(photos, %w[receipt invoice statement contract mountains].map { file.("#{_1}.png", 2048, "image/png") })
expect("five images list three names and how many more") do
  soon.call { names.(photos) == "receipt.png, invoice.png, and statement.png and 2 more" }
end
choose.(photos, [ file.("tiny.png", 500, "image/png") ])
expect("a refusal after a choice keeps the five shown and held") do
  soon.call { errors.call.last&.last == "File is smaller than 1024 bytes" } &&
    names.(photos).end_with?("and 2 more") && held.(photos).size == 5
end

drag.(photos, "dragenter")
expect("files dragged over the dropzone ring the button") do
  soon.call { !attr(%(#{photos} [data-slot="kibo-ui-dropzone-surface"]), "data-dragging").nil? }
end
expect("in the ring colour, 1px, once the button's transition has run") do
  soon.call { js(%(getComputedStyle(document.querySelector('#{photos} [data-slot="kibo-ui-dropzone-surface"]')).boxShadow)).include?(" 0px 0px 0px 1px") }
end
drag.(photos, "dragleave")
expect("leaving takes the ring away") do
  soon.call { attr(%(#{photos} [data-slot="kibo-ui-dropzone-surface"]), "data-dragging").nil? }
end
drag.(photos, "dragenter")
drag.(photos, "drop", [ file.("dropped-a.png", 4096, "image/png"), file.("dropped-b.png", 4096, "image/png") ])
expect("a drop of two images lists them and says drop") do
  soon.call { names.(photos) == "dropped-a.png and dropped-b.png" && drops.call.last == [ "kibo-ui-dropzone-photos", %w[dropped-a.png dropped-b.png] ] }
end
expect("the input holds the dropped files for the form, and the ring is gone") do
  held.(photos) == %w[dropped-a.png dropped-b.png] && attr(%(#{photos} [data-slot="kibo-ui-dropzone-surface"]), "data-dragging").nil?
end

js(%((() => { const input = document.querySelector('#{photos} input[type="file"]'); window.kiboOpened = 0;
  input.click = () => { window.kiboOpened += 1; }; return true; })()))
click %(#{photos} [data-slot="kibo-ui-dropzone-surface"])
expect("a click on the button opens the picker") { soon.call { js("window.kiboOpened") == 1 } }
js(%(void document.querySelector('#{photos} [data-slot="kibo-ui-dropzone-surface"]').scrollIntoView({ block: "center" })))
focus %(#{photos} [data-slot="kibo-ui-dropzone-surface"])
press "Enter"
expect("Enter on the focused button opens it") { soon.call { js("window.kiboOpened") == 2 } }
press " "
expect("and Space") { soon.call { js("window.kiboOpened") == 3 } }

cover = "#kibo-ui-dropzone-cover"
expect("one file at a time: the cover's input takes one") { attr(%(#{cover} input[type="file"]), "multiple").nil? }
choose.(cover, [ file.("a.png", 100, "image/png"), file.("b.png", 100, "image/png") ])
expect("two files in the cover dropzone are too many") do
  soon.call { errors.call.last == [ "kibo-ui-dropzone-cover", "Too many files" ] }
end
choose.(cover, [ file.("cover.txt", 100, "text/plain") ])
expect("the cover's refusal names every accepted type") do
  soon.call { errors.call.last&.last == "File type must be one of image/*, .png, .jpg, .jpeg" }
end
choose.(cover, [ pixel ])
expect("an image chosen covers the button") do
  soon.call do
    js(%((() => { const image = document.querySelector('#{cover} [data-slot="kibo-ui-dropzone-image"]');
      return Boolean(image && image.src.startsWith("blob:") && image.complete && image.naturalWidth === 1 && image.alt === "cover.png"); })()))
  end
end
expect("over the whole button, the names hidden") do
  box = js(%((() => { const image = document.querySelector('#{cover} [data-slot="kibo-ui-dropzone-image"]').getBoundingClientRect();
    const surface = document.querySelector('#{cover} [data-slot="kibo-ui-dropzone-surface"]').getBoundingClientRect();
    return [Math.round(image.width - surface.width), Math.round(image.height - surface.height), Math.round(image.top - surface.top)]; })()))
  box.all? { _1.abs <= 2 } && !shown.(cover, "content") && !shown.(cover, "empty")
end
shot "cover"

disabled = "#kibo-ui-dropzone-disabled"
js(%((() => { const input = document.querySelector('#{disabled} input[type="file"]'); window.kiboDisabledOpened = 0;
  input.click = () => { window.kiboDisabledOpened += 1; }; return true; })()))
click %(#{disabled} [data-slot="kibo-ui-dropzone-surface"])
drag.(disabled, "dragenter")
drag.(disabled, "drop", [ file.("ignored.png", 2048, "image/png") ])
expect("the disabled dropzone takes no click, ring or drop") do
  sleep 0.3
  js("window.kiboDisabledOpened").zero? && shown.(disabled, "empty") && held.(disabled).empty? &&
    attr(%(#{disabled} [data-slot="kibo-ui-dropzone-surface"]), "data-dragging").nil? &&
    drops.call.none? { _1.first == "kibo-ui-dropzone-disabled" }
end
