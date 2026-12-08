# frozen_string_literal: true

# Files chosen in the first dropzone list as the original's rows: a rule
# under each and none around it, a 40 px tile, the name in small text.
zone = '[data-slot="supabase-dropzone-nextjs"]'
rows = "#{zone} [data-slot=\"file-input-items\"] > [data-slot=\"attachment\"]"
style = ->(selector, property) { js(%(getComputedStyle(document.querySelector(#{selector.to_json})).#{property})) }

js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  const input = document.querySelector(#{"#{zone} input[type=file]".to_json})
  const files = new DataTransfer()
  files.items.add(new File([new Uint8Array(2048)], "receipt.png", { type: "image/png" }))
  files.items.add(new File([new Uint8Array(4096)], "invoice.png", { type: "image/png" }))
  input.files = files.files
  input.dispatchEvent(new Event("change", { bubbles: true }))
JS
wait 0.5

expect("each chosen file is a row") { count(rows) == 2 }
expect("ruled underneath") { style.call(rows, "borderBottomWidth") == "1px" && style.call(rows, "borderTopWidth") == "0px" }
expect("not a chip") { style.call(rows, "borderTopLeftRadius") == "0px" && style.call(rows, "backgroundColor") == "rgba(0, 0, 0, 0)" }
expect("with a 40 px tile") { style.call("#{rows} [data-slot=\"attachment-media\"]", "width") == "40px" }
expect("and the name in small text") { style.call("#{rows} [data-slot=\"attachment-title\"]", "fontSize") == "14px" }
expect("the name over its size") { text(rows).include?("receipt.png") && text(rows).include?("2.0 KB") }
shot "rows"
