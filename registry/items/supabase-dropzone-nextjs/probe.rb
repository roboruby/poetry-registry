# frozen_string_literal: true

# The first dropzone takes two images of 10 MB at most. Real files are
# offered through its input, as the picker hands them over, and are checked
# by Poetry's own file-drop controller. The chosen ones list as the
# original's rows. A file over the count, of another type or too large stays
# in the list in error with its reason, counted in the line under the list;
# the card is destructive and the Upload files row is gone while any is
# listed, and no refused file is in what the form would post. A refused row
# leaves by its remove button, by the pointer or the keyboard, which hands
# focus on to the row left beside it, and removing a chosen file admits the
# one that waited only for room. The second dropzone takes one file and
# does the same with a second one dropped on it.
zone = '[data-slot="supabase-dropzone-nextjs"]:nth-of-type(1)'
single = '[data-slot="supabase-dropzone-nextjs"]:nth-of-type(2)'
rows = %(#{zone} [data-slot="file-input-items"] > [data-slot="attachment"])
refused = %(#{rows}[data-rejected][data-upload-state="error"])
line = %(#{zone} [data-slot="file-input-errors"] > [data-slot="file-input-error"])
upload = %(#{zone} [data-slot="supabase-dropzone-nextjs-actions"])
card = "#{zone} form"
style = ->(selector, property) { js(%(getComputedStyle(document.querySelector(#{selector.to_json})).#{property})) }
# Each row of a dropzone: its name, the line under it, and whether it is a refused file's.
list = lambda do |within|
  js(<<~JS)
    Array.from(document.querySelectorAll(#{%(#{within} [data-slot="file-input-items"] > [data-slot="attachment"]).to_json})).map((row) => [
      row.querySelector("[data-slot=attachment-title]").textContent,
      row.querySelector("[data-slot=attachment-description]").textContent,
      row.matches("[data-rejected][data-upload-state=error]") ? "refused" : "listed"
    ])
  JS
end
# Files of a name, a type and a size, handed to a dropzone in one go:
# through its input as the picker hands a selection over, or by a drop on
# it. An image is a real one-pixel PNG padded to its size, so its tile
# draws a picture.
offer = lambda do |within, *files, by: :picker|
  js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
    const pixel = Uint8Array.from(atob("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg=="), (byte) => byte.charCodeAt(0))
    const input = document.querySelector(#{"#{within} input[type=file]".to_json})
    const offered = new DataTransfer()
    for (const [name, type, size] of #{files.to_json}) {
      const head = type === "image/png" ? pixel : new Uint8Array(0)
      offered.items.add(new File([head, new Uint8Array(size - head.length)], name, { type }))
    }
    if (#{by.to_json} === "drop") {
      input.closest("[data-slot=file-input]").dispatchEvent(new DragEvent("drop", { bubbles: true, cancelable: true, dataTransfer: offered }))
    } else {
      input.files = offered.files
      input.dispatchEvent(new Event("change", { bubbles: true }))
    }
  JS
  wait 0.5
end
posted = ->(within) { js(%(new FormData(document.querySelector(#{"#{within} form".to_json})).getAll("files[]").map((file) => file.name))) }
focused_row = -> { js(%(document.activeElement.closest("[data-slot=attachment]")?.querySelector("[data-slot=attachment-title]").textContent ?? null)) }
# How far one element begins under the end of another, in pixels.
under = lambda do |above, below|
  js(%(document.querySelector(#{below.to_json}).getBoundingClientRect().top - document.querySelector(#{above.to_json}).getBoundingClientRect().bottom)).round
end
resting = [ style.call(card, "borderTopColor"), style.call(card, "backgroundColor") ]

offer.call(zone, [ "receipt.png", "image/png", 2048 ], [ "invoice.png", "image/png", 4096 ], [ "statement.png", "image/png", 1024 ])

expect("three images where two are allowed: two listed with their sizes, the third kept in error with its reason") do
  list.call(zone) == [ [ "receipt.png", "2.0 KB", "listed" ], [ "invoice.png", "4.0 KB", "listed" ],
                       [ "statement.png", "Not added: at most 2 files", "refused" ] ]
end
expect("the line under the list counts it") { count(line) == 1 && text(line) == "1 file was not added" }
expect("the list begins 16 px under the zone's text and the line 8 px under the list") do
  under.call("#{zone} [data-slot=\"file-input-dropzone\"]", rows) == 16 && under.call("#{rows}:last-child", line) == 8
end
expect("the dropzone says a refused file is listed") { attr("#{zone} [data-slot=\"file-input\"]", "data-rejected") == "" }
expect("ruled underneath") { style.call(rows, "borderBottomWidth") == "1px" && style.call(rows, "borderTopWidth") == "0px" }
expect("not a chip") { style.call(rows, "borderTopLeftRadius") == "0px" && style.call(rows, "backgroundColor") == "rgba(0, 0, 0, 0)" }
expect("with a 40 px tile") { style.call("#{rows} [data-slot=\"attachment-media\"]", "width") == "40px" }
expect("and the name in small text") { style.call("#{rows} [data-slot=\"attachment-title\"]", "fontSize") == "14px" }
expect("a refused row is ruled and tiled as any row, its picture at full strength") do
  %w[borderBottomColor borderBottomWidth].all? { style.call(refused, _1) == style.call(rows, _1) } &&
    %w[backgroundColor color opacity width].all? do
      style.call("#{refused} [data-slot=\"attachment-media\"]", _1) == style.call("#{rows} [data-slot=\"attachment-media\"]", _1)
    end
end
expect("only its reason is destructive") do
  style.call("#{refused} [data-slot=\"attachment-description\"]", "color") == style.call(line, "color") &&
    style.call("#{rows} [data-slot=\"attachment-description\"]", "color") != style.call(line, "color")
end
expect("the card is destructive while it is listed") do
  style.call(card, "borderTopColor") == style.call(line, "color") && style.call(card, "backgroundColor") != resting.last
end
expect("the Upload files row is gone") { !visible?(upload) }
expect("the refused file is not in what the form posts") { posted.call(zone) == %w[receipt.png invoice.png] }
shot "over-the-limit"

offer.call(zone, [ "notes.txt", "text/plain", 512 ], [ "scan.png", "image/png", (10 * 1024 * 1024) + 1 ])

expect("a text file and an image over 10 MB stay listed in error too, each with its reason") do
  list.call(zone).last(3) == [ [ "statement.png", "Not added: at most 2 files", "refused" ],
                               [ "notes.txt", "Not an accepted file type", "refused" ],
                               [ "scan.png", "Larger than 10.0 MB", "refused" ] ]
end
expect("the line counts all three") { text(line) == "3 files were not added" }
expect("and none of them is posted") { posted.call(zone) == %w[receipt.png invoice.png] }
shot "refused"

click %(#{rows}:nth-child(4) [data-upload-action="remove"])
expect("the text file's remove button takes its row away") { list.call(zone).map(&:first) == %w[receipt.png invoice.png statement.png scan.png] }
expect("the line counts the two left") { text(line) == "2 files were not added" }
expect("the Upload files row stays away while a refused file is listed") { !visible?(upload) }

focus "#{zone} input[type=file]"
press "Tab"
expect("Tab goes from the dropzone to the first row's remove button") { focused_row.call == "receipt.png" }
expect("and the row takes no ring of its own around the button's") { style.call(rows, "boxShadow") == "none" }
3.times { press "Tab" }
expect("and on to the last row's") { focused_row.call == "scan.png" }
press "Enter"
expect("Enter on it takes the large image's row away") { list.call(zone).map(&:first) == %w[receipt.png invoice.png statement.png] }
expect("and hands focus to the remove button of the row before it, now the last") { focused_row.call == "statement.png" }
expect("one refused file is left and counted") { count(refused) == 1 && text(line) == "1 file was not added" }

click %(#{rows}:nth-child(1) [data-upload-action="remove"])
wait 0.5
expect("removing a chosen file admits the one that waited for room") do
  list.call(zone) == [ [ "invoice.png", "4.0 KB", "listed" ], [ "statement.png", "1.0 KB", "listed" ] ]
end
expect("no refused file is listed and the line is gone") do
  count(refused).zero? && count(line).zero? && attr("#{zone} [data-slot=\"file-input\"]", "data-rejected").nil?
end
expect("the card rests again") { [ style.call(card, "borderTopColor"), style.call(card, "backgroundColor") ] == resting }
expect("the Upload files row is back, its button 8 px under the list") do
  visible?(upload) && under.call("#{rows}:last-child", "#{upload} [type=\"submit\"]") == 8
end
shot "healed"

# The demo has no host to answer: the post is held back and read.
js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  document.addEventListener("submit", (event) => {
    event.preventDefault()
    window.supabaseDropzonePosted = new FormData(event.target).getAll("files[]").map((file) => file.name)
  }, true)
JS
click %(#{upload} [type="submit"])
expect("Upload files posts the two files listed") { js("window.supabaseDropzonePosted") == %w[invoice.png statement.png] }

offer.call(single, [ "avatar.png", "image/png", 3072 ], [ "second.png", "image/png", 1024 ], by: :drop)
expect("two images dropped on the dropzone for one file: the first listed, the second kept in error") do
  list.call(single) == [ [ "avatar.png", "3.0 KB", "listed" ], [ "second.png", "Not added: at most 1 file", "refused" ] ]
end
click %(#{single} [data-slot="attachment"]:nth-child(1) [data-upload-action="remove"])
expect("and takes the second once the first is removed") { list.call(single) == [ [ "second.png", "1.0 KB", "listed" ] ] }
