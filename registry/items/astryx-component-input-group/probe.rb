# frozen_string_literal: true

# The group's wiring and joins: the row is a group named by its label and
# described by its description and status, the input is named by the
# group's label and its own, the members share their borders (each
# overlapping the one before by 1px, the outer corners round, the inner
# ones square), a focused input rises above its neighbours, every member
# fills the row's height at each size, a status changes no border, and a
# disabled group dims to half.
group = ->(name) { "astryx-input-group-demo-#{name}" }
members = lambda do |name|
  js(<<~JS)
    Array.from(document.getElementById(#{group.call(name).to_json}).children).map((e) => {
      const r = e.getBoundingClientRect(), s = getComputedStyle(e)
      return { slot: e.dataset.slot, left: r.left, right: r.right, width: r.width, height: r.height,
               ss: s.borderStartStartRadius, es: s.borderEndStartRadius, se: s.borderStartEndRadius, ee: s.borderEndEndRadius,
               z: s.zIndex, border: s.borderTopColor }
    })
  JS
end
row_height = ->(name) { js(%(document.getElementById(#{group.call(name).to_json}).getBoundingClientRect().height)) }

# The row is a group, named by the label and described by the description and the status.
price = "##{group.call("price")}"
expect("the Price row is a group") { attr(price, "role") == "group" }
expect("named by the label, a span reading Price") do
  attr(price, "aria-labelledby") == "#{group.call("price")}-label" &&
    js(%(((l) => l && l.tagName === "SPAN" && l.textContent.trim() === "Price")(document.getElementById("#{group.call("price")}-label"))))
end
expect("a group with neither a description nor a status is described by nothing") { attr(price, "aria-describedby").nil? }
amount = group.call("amount")
expect("the Amount row is described by its description, then its status") do
  attr("##{amount}", "aria-describedby") == "#{amount}-desc #{amount}-status" &&
    text("##{amount}-desc") == "Enter the amount in USD" && text("##{amount}-status") == "Price is required"
end
expect("the status shows detached under the row") do
  js(%(document.getElementById("#{amount}-status").dataset.variant)) == "detached" &&
    js(%(document.getElementById("#{amount}-status").getBoundingClientRect().top - document.getElementById(#{amount.to_json}).getBoundingClientRect().bottom)) >= 3.5
end

# The input is named by the group's label, then its own.
expect("the Price input is named Price, then Amount") do
  attr("##{group.call("price")}-input", "aria-labelledby") == "#{group.call("price")}-label #{group.call("price")}-input-label" &&
    text("##{group.call("price")}-input-label") == "Amount"
end
expect("its own name is hidden and takes no space") do
  js(%(document.getElementById("#{group.call("price")}-input-label").getBoundingClientRect().width)) <= 1
end
expect("the Amount input shares the group's description and status and is required") do
  attr("##{amount}-input", "aria-describedby") == "#{amount}-desc #{amount}-status" && attr("##{amount}-input", "aria-required") == "true"
end
expect("the group's status does not mark the input invalid") { attr("##{amount}-input", "aria-invalid").nil? }

# The joins: https:// | input | .com.
website = members.call("website")
note("the Website row's members", website)
text_cell, input, suffix = website
expect("the row holds a text cell, the input and a text cell") do
  website.map { _1["slot"] } == %w[astryx-component-input-group-text input astryx-component-input-group-text]
end
expect("the outer corners are 8px and the inner ones square") do
  [ text_cell["ss"], text_cell["es"], suffix["se"], suffix["ee"] ].all? { _1 == "8px" } &&
    [ text_cell["se"], text_cell["ee"], input["ss"], input["es"], input["se"], input["ee"], suffix["ss"], suffix["es"] ].all? { _1 == "0px" }
end
expect("each member overlaps the one before by its 1px border") do
  (text_cell["right"] - input["left"] - 1).abs < 0.1 && (input["right"] - suffix["left"] - 1).abs < 0.1
end
expect("the input takes the free width") { input["width"] > 4 * [ text_cell["width"], suffix["width"] ].max }
expect("the text cells and the input share one line colour at rest") { text_cell["border"] == input["border"] && input["border"] == suffix["border"] }
# That colour is the control border: the foreground at 45% over the background.
edge = js(<<~JS)
  (() => {
    const probe = document.createElement("span")
    probe.style.color = "color-mix(in oklab, var(--foreground) 45%, var(--background))"
    document.body.appendChild(probe)
    const want = getComputedStyle(probe).color
    probe.remove()
    return want
  })()
JS
expect("the text cell's and the input's resting border equal the 45% foreground mix (#{edge})") do
  text_cell["border"] == edge && input["border"] == edge && suffix["border"] == edge
end
look = js(<<~JS)
  ((cell) => {
    const s = getComputedStyle(cell)
    return { size: s.fontSize, line: s.lineHeight, pad: [s.paddingLeft, s.paddingRight], wrap: s.whiteSpace, shrink: s.flexShrink,
             fill: s.backgroundColor, ink: s.color }
  })(document.querySelector("##{group.call("website")} > [data-slot='astryx-component-input-group-text']"))
JS
note("the text cell", look)
expect("a text cell is 14/20 on one line, 8px each side, never shrunk") do
  look["size"] == "14px" && look["line"] == "20px" && look["pad"] == %w[8px 8px] && look["wrap"] == "nowrap" && look["shrink"] == "0"
end

# A focused input rises above its neighbours, so its ring shows in full.
expect("at rest the input sits above the text cells") { input["z"] == "1" && text_cell["z"] == "auto" && suffix["z"] == "auto" }
focus "##{group.call("website")}-input"
wait 0.4 # the input's own ring eases in over 150ms
focused = members.call("website")
expect("focused, it rises above both") { focused[1]["z"] == "2" }
expect("its border is drawn over the .com cell's at the seam") do
  seam = focused[2]["left"] + 0.5
  js(%(document.elementFromPoint(#{seam}, document.getElementById("#{group.call("website")}-input").getBoundingClientRect().top + 16).id)) ==
    "#{group.call("website")}-input"
end
expect("and its ring is drawn round it") do
  js(%(getComputedStyle(document.getElementById("#{group.call("website")}-input")).boxShadow)).to_s.match?(/0px 0px 0px 3px/)
end
shot "focused website input"

# The search's button is a member: the row's height, its end corners round, its start square.
search = members.call("search")
button = search.last
expect("the Search button fills the 32px row, round only at the end") do
  button["slot"] == "button" && (button["height"] - 32).abs < 0.1 &&
    button["ss"] == "0px" && button["es"] == "0px" && button["se"] == "8px" && button["ee"] == "8px"
end
expect("and overlaps the input before it by 1px") { (search[1]["right"] - button["left"] - 1).abs < 0.1 }

# Every member fills its row: 28, 32 and 36px.
{ "small" => 28, "medium" => 32, "large" => 36, "price" => 32 }.each do |name, height|
  expect("the #{name} row is #{height}px and each member fills it") do
    (row_height.call(name) - height).abs < 0.1 && members.call(name).all? { (_1["height"] - height).abs < 0.1 }
  end
end
expect("the small row's Paste button is round only at the start") do
  paste = members.call("small").first
  paste["slot"] == "button" && paste["ss"] == "8px" && paste["es"] == "8px" && paste["se"] == "0px" && paste["ee"] == "0px"
end

# A status changes no border: the row carries it for a host's stylesheet.
errored = members.call("amount")
expect("the Amount row carries its status") { attr("##{amount}", "data-status") == "error" }
expect("its input's border is the colour of an input's in a group without a status, and so are its text cells'") do
  errored.map { _1["slot"] } == %w[astryx-component-input-group-text input astryx-component-input-group-text] &&
    errored.all? { _1["border"] == input["border"] }
end

# A disabled group dims to half and is marked disabled; its controls are disabled.
disabled = "##{group.call("disabled")}"
expect("the disabled row is aria-disabled and at half opacity") do
  attr(disabled, "aria-disabled") == "true" && js(%(getComputedStyle(document.querySelector(#{disabled.to_json})).opacity)) == "0.5"
end
expect("its input and its button are disabled") do
  js(%(document.getElementById("#{group.call("disabled")}-input").disabled)) &&
    js(%(document.querySelector("#{disabled} > [data-slot='button']").disabled))
end
expect("an enabled row is not marked") { attr(price, "aria-disabled").nil? }
