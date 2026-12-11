# frozen_string_literal: true

# The Upload file box opens the picker on a press anywhere on it and on
# Enter on its button, which is its tab stop and takes the focus colour on
# the box's edge. A chosen file shows its name and names the button; the
# clear button empties the input and the names, gives focus back to the
# button and dispatches change. The resume field refuses a file over 5 MB
# and a file of another type with the original's words as its error
# status, and a good file takes the rejection away. The dropzone keeps
# five of six images and says "Maximum 5 files allowed", names a refused
# text file beside the images it keeps, says "Drop files here" while files
# are dragged over it, and puts dropped files in its native input. The
# disabled field says why on focus and opens nothing; the busy one holds
# back a press on its label.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

input = ->(id) { %(document.getElementById(#{id.to_json})) }
root = ->(id) { %(#{input.call(id)}.closest('[data-slot="astryx-component-file-input"]')) }
scope = ->(id) { %([data-slot="astryx-component-file-input"]:has(##{id})) }
part = ->(id, name) { %(#{root.call(id)}.querySelector('[data-slot="astryx-component-file-input-#{name}"]')) }
names = ->(id) { js(%(#{part.call(id, "names")}.textContent)) }
held = ->(id) { js(%(Array.from(#{input.call(id)}.files).map((file) => file.name))) }
shown = ->(id, name) { js(%(getComputedStyle(#{part.call(id, name)}).display !== "none")) }
rejection = lambda do |id|
  js(%(((el) => el && !el.hidden ? el.textContent.trim() : null)(document.getElementById(#{"#{id}-rejection".to_json}))))
end
picks = ->(id) { js(%(window.astryxFilePicks.filter((pick) => pick.id === #{id.to_json}))) }
last_change = -> { js("window.astryxFileChanges.at(-1)") }
reach = lambda do |id|
  js(%(void #{root.call(id)}.scrollIntoView({ block: "center" })))
  sleep 0.2
end
# Files as the picker gives them: a DataTransfer's list on the native
# input, then its change event. Each file is [name, bytes, type].
choose = lambda do |id, files|
  js(%(void ((el, files) => { const transfer = new DataTransfer(); for (const [name, size, type] of files) transfer.items.add(new File([new Uint8Array(size)], name, { type })); el.files = transfer.files; el.dispatchEvent(new Event("change", { bubbles: true })) })(#{input.call(id)}, #{files.to_json})))
end
# A drag event on the box carrying files.
drag = lambda do |id, type, files|
  js(%(void ((box, files) => { const transfer = new DataTransfer(); for (const [name, size, kind] of files) transfer.items.add(new File([new Uint8Array(size)], name, { type: kind })); box.dispatchEvent(new DragEvent(#{type.to_json}, { bubbles: true, cancelable: true, dataTransfer: transfer })) })(#{part.call(id, "box")}, #{files.to_json})))
end

# Every click a native file input gets, and whether it was held back.
js(%(void (() => { window.astryxFilePicks = []; document.addEventListener("click", (event) => { if (event.target.matches?.('input[type="file"]')) window.astryxFilePicks.push({ id: event.target.id, held: event.defaultPrevented }) }) })()))
js(%(void (() => { window.astryxFileChanges = []; document.addEventListener("community--astryx-component-file-input:change", (event) => window.astryxFileChanges.push({ id: event.target.querySelector('input[type="file"]').id, names: event.detail.names, count: event.detail.files.length })) })()))

upload = "astryx-file-input-upload"
reach.call(upload)
expect("the box is one 32px line with the glyph and the placeholder, its button named by the label") do
  js(%(#{part.call(upload, "box")}.getBoundingClientRect().height)) == 32 &&
    js(%(#{part.call(upload, "prompt")}.textContent)) == "Click to browse" &&
    js(%(#{part.call(upload, "trigger")}.getAttribute("aria-label"))) == "Upload file" && shown.call(upload, "glyph")
end
expect("the field is 350px wide, from width:") { js(%(#{root.call(upload)}.closest('[data-slot="field"]').getBoundingClientRect().width)) == 350 }
click %(#{scope.call(upload)} [data-slot="astryx-component-file-input-prompt"])
expect("a press on the box opens the picker") { soon.call { picks.call(upload).size == 1 && picks.call(upload).last["held"] == false } }
focus %(#{scope.call(upload)} [data-slot="astryx-component-file-input-trigger"])
expect("its button has focus and the box's edge takes the focus colour") do
  js(%(document.activeElement === #{part.call(upload, "trigger")} && #{part.call(upload, "box")}.matches(":focus-within")))
end
press "Enter"
expect("Enter on the button opens the picker") { soon.call { picks.call(upload).size == 2 } }

choose.call(upload, [ [ "quarterly-report-final-version-with-every-appendix-attached.pdf", 1200, "application/pdf" ] ])
expect("a long name ends in an ellipsis and leaves the field 350px wide") do
  soon.call { names.call(upload).start_with?("quarterly-report") } &&
    js(%(#{root.call(upload)}.closest('[data-slot="field"]').getBoundingClientRect().width)) == 350 &&
    js(%(#{part.call(upload, "box")}.getBoundingClientRect().width)) == 350 &&
    js(%(((el) => el.scrollWidth > el.clientWidth)(#{part.call(upload, "names")})))
end
choose.call(upload, [ [ "report.pdf", 1200, "application/pdf" ] ])
expect("a chosen file shows its name in place of the placeholder, with the clear button") do
  soon.call { names.call(upload) == "report.pdf" && !shown.call(upload, "prompt") && shown.call(upload, "clear") }
end
expect("the button is named by the label and the file") do
  js(%(#{part.call(upload, "trigger")}.getAttribute("aria-label"))) == "Upload file, report.pdf"
end
expect("the choice dispatches change with its names") { last_change.call == { "id" => upload, "names" => [ "report.pdf" ], "count" => 1 } }
expect("the native input keeps the file for the form") { held.call(upload) == [ "report.pdf" ] && js(%(#{input.call(upload)}.name)) == "upload" }

click %(#{scope.call(upload)} [data-slot="astryx-component-file-input-clear"] button)
expect("clear empties the names and the input, and the placeholder comes back") do
  soon.call { names.call(upload) == "" && held.call(upload) == [] && shown.call(upload, "prompt") && !shown.call(upload, "clear") }
end
expect("clear gives focus back to the box's button") { soon.call { js(%(document.activeElement === #{part.call(upload, "trigger")})) } }
expect("clear dispatches change with no files") { last_change.call == { "id" => upload, "names" => [], "count" => 0 } }
expect("clear opened no picker") { stays.call { picks.call(upload).size == 2 } }

# The resume field: a type and a size limit.
resume = "astryx-file-input-resume"
reach.call(resume)
choose.call(resume, [ [ "big.pdf", 6 * 1024 * 1024, "application/pdf" ] ])
expect("a file over 5 MB is left out with the original's words as the error status") do
  soon.call { rejection.call(resume) == "\"big.pdf\" exceeds 5.0 MB limit" }
end
expect("the rejection empties the input, marks the button invalid and describes it, and shows the error glyph") do
  held.call(resume) == [] && names.call(resume) == "" &&
    js(%(#{part.call(resume, "trigger")}.getAttribute("aria-invalid"))) == "true" &&
    js(%(#{part.call(resume, "trigger")}.getAttribute("aria-describedby"))) == "#{resume}-desc #{resume}-rejection" &&
    shown.call(resume, "rejection-glyph") && js(%(#{root.call(resume)}.hasAttribute("data-rejected")))
end
choose.call(resume, [ [ "photo.png", 2048, "image/png" ] ])
expect("a file of another type is named in the error status") do
  soon.call { rejection.call(resume) == "\"photo.png\" is not an accepted file type" }
end
choose.call(resume, [ [ "cv.docx", 4096, "application/vnd.openxmlformats-officedocument.wordprocessingml.document" ] ])
expect("a good file takes the rejection away and shows its name") do
  soon.call do
    rejection.call(resume).nil? && names.call(resume) == "cv.docx" && !shown.call(resume, "rejection-glyph") &&
      js(%(#{part.call(resume, "trigger")}.hasAttribute("aria-invalid"))) == false &&
      js(%(#{part.call(resume, "trigger")}.getAttribute("aria-describedby"))) == "#{resume}-desc"
  end
end

# The dropzone: several images, five at most, 5 MB each.
photos = "astryx-file-input-photos"
reach.call(photos)
expect("the dropzone posts its files as photos[] and takes several") do
  js(%(#{input.call(photos)}.name)) == "photos[]" && js(%(#{input.call(photos)}.multiple)) &&
    js(%(#{part.call(photos, "box")}.getBoundingClientRect().height)) == 98
end
six = (1..6).map { |n| [ "photo-#{n}.jpg", 1024, "image/jpeg" ] }
choose.call(photos, six)
expect("six images keep the first five and say the maximum") do
  soon.call do
    rejection.call(photos) == "Maximum 5 files allowed" && held.call(photos) == (1..5).map { |n| "photo-#{n}.jpg" } &&
      names.call(photos) == (1..5).map { |n| "photo-#{n}.jpg" }.join(", ")
  end
end
expect("a dropzone's names show alone, without the glyph, the clear button under them") do
  !shown.call(photos, "glyph") && shown.call(photos, "clear") &&
    js(%(#{part.call(photos, "clear")}.getBoundingClientRect().top > #{part.call(photos, "names")}.getBoundingClientRect().bottom))
end
choose.call(photos, [ [ "a.jpg", 1024, "image/jpeg" ], [ "notes.txt", 100, "text/plain" ], [ "b.png", 1024, "image/png" ] ])
expect("a refused file is named beside the images kept") do
  soon.call { rejection.call(photos) == "\"notes.txt\" is not an accepted file type" && names.call(photos) == "a.jpg, b.png" }
end
expect("the button is named by the label and both names") do
  js(%(#{part.call(photos, "trigger")}.getAttribute("aria-label"))) == "Dropzone with constraints, a.jpg, b.png"
end
click %(#{scope.call(photos)} [data-slot="astryx-component-file-input-clear"] button)
expect("the dropzone clears") { soon.call { names.call(photos) == "" && held.call(photos) == [] && rejection.call(photos).nil? } }

drag.call(photos, "dragenter", [ [ "c.jpg", 1024, "image/jpeg" ] ])
expect("files dragged over the dropzone take the accent and say Drop files here") do
  soon.call do
    js(%(#{root.call(photos)}.hasAttribute("data-dragging"))) && shown.call(photos, "hint") && !shown.call(photos, "prompt") &&
      js(%(#{part.call(photos, "hint")}.textContent)) == "Drop files here"
  end
end
shot "dragging"
drag.call(photos, "drop", [ [ "c.jpg", 1024, "image/jpeg" ], [ "d.jpg", 1024, "image/jpeg" ] ])
expect("dropped files land in the native input and show their names") do
  soon.call { held.call(photos) == [ "c.jpg", "d.jpg" ] && names.call(photos) == "c.jpg, d.jpg" && !js(%(#{root.call(photos)}.hasAttribute("data-dragging"))) }
end
expect("the drop dispatches change") { last_change.call == { "id" => photos, "names" => [ "c.jpg", "d.jpg" ], "count" => 2 } }
js(%(void ((r) => { r.removeAttribute("data-has-files"); r.querySelector('[data-slot="astryx-component-file-input-names"]').textContent = ""; r.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true })) })(#{root.call(photos)})))
expect("a morph that puts the server's markup back gets the names back") do
  soon.call { names.call(photos) == "c.jpg, d.jpg" && js(%(#{root.call(photos)}.hasAttribute("data-has-files"))) && held.call(photos) == [ "c.jpg", "d.jpg" ] }
end

# The disabled field says why and opens nothing.
locked = "astryx-file-input-locked"
reach.call(locked)
focus %(#{scope.call(locked)} [data-slot="astryx-component-file-input-trigger"])
expect("its button keeps its tab stop, aria-disabled") do
  js(%(document.activeElement === #{part.call(locked, "trigger")} && #{part.call(locked, "trigger")}.getAttribute("aria-disabled") === "true"))
end
expect("focus on it shows why") do
  soon.call { js(%(Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).some((tip) => !tip.hidden && tip.textContent.includes("locked until your profile is verified")))) }
end
expect("the reason describes its button") do
  js(%(#{part.call(locked, "trigger")}.getAttribute("aria-describedby"))).include?("#{locked}-disabled-reason")
end
click %(#{scope.call(locked)} [data-slot="astryx-component-file-input-prompt"])
click %(label[for="#{locked}"])
expect("a press on it or on its label opens no picker") { stays.call { picks.call(locked).empty? } }
expect("its native input is disabled, so it posts nothing") { js(%(#{input.call(locked)}.disabled)) }

# The busy field holds a press back.
busy = "astryx-file-input-busy"
reach.call(busy)
click %(#{scope.call(busy)} [data-slot="astryx-component-file-input-prompt"])
expect("a press on a busy box opens no picker") { stays.call { picks.call(busy).empty? } }
click %(label[for="#{busy}"])
expect("a press on its label reaches the input and is held back") { soon.call { picks.call(busy).map { _1["held"] } == [ true ] } }
expect("its button is busy and its spinner shows") do
  js(%(#{part.call(busy, "trigger")}.getAttribute("aria-busy"))) == "true" && shown.call(busy, "spinner") && !js(%(#{part.call(busy, "glyph")}))
end
