# frozen_string_literal: true

# The grip is a 12px wide, 16px tall box in a side by side group, drawing its
# dots through a mask; an arrow key on a focused handle still moves the split.
handle = '.creative-tim-resizable > [data-slot="resizable-panel-group"] > [data-slot="resizable-handle"]'
grip = "#{handle} > div"
box = js(%(JSON.stringify(document.querySelector(#{grip.to_json}).getBoundingClientRect().toJSON())))
size = JSON.parse(box)
note("grip box", "#{size["width"]} x #{size["height"]}")
expect("grip is 12px wide") { size["width"].round == 12 }
expect("grip is 16px tall") { size["height"].round == 16 }
mask = js(%(getComputedStyle(document.querySelector(#{grip.to_json}), "::before").maskImage))
expect("the dots are drawn by a mask") { mask != "none" && !mask.to_s.empty? }
expect("the dots are 10px") { js(%(getComputedStyle(document.querySelector(#{grip.to_json}), "::before").width)) == "10px" }
before = attr(handle, "aria-valuenow").to_f
focus handle
press "ArrowRight"
expect("an arrow moves the split") { attr(handle, "aria-valuenow").to_f != before }
shot("grip")
