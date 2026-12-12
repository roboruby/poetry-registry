# frozen_string_literal: true

# The field's wiring and geometry: each label names its control, the
# control's aria-describedby names the description and the status, an
# error sets aria-invalid, the label's info tip previews its help on
# keyboard focus, an attached status tucks under its control by half a
# control's height and is painted below it, a detached one sits under it
# with its glyph, and a form layout whose default is required leaves the
# required mark off while the two fields share its label column. Then the
# status a host's script sets: writing the live fields' status and message
# values shows, swaps and clears the message box, aria-invalid,
# aria-describedby and data-invalid together, and announces the message.
field = ->(name) { "astryx-field-demo-#{name}" }

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
box = lambda do |id|
  js(%(((e) => e && ((r) => ({ top: r.top, bottom: r.bottom, left: r.left, right: r.right, width: r.width, height: r.height }))(e.getBoundingClientRect()))(document.getElementById(#{id.to_json}))))
end

# The label reaches the control.
reaches = lambda do |name|
  js(%(((label) => !!label && label.control === document.getElementById(#{field.call(name).to_json}))(document.querySelector('label[for="#{field.call(name)}"]'))))
end
expect("the Email label's for reaches its input") { reaches.call("email") }
expect("so does every label in the demo, the hidden one included") { %w[phone api-key search workspace username bio display-name website].all? { reaches.call(_1) } }
expect("the label's text reads Email, then its Required mark") { text(%(label[for="#{field.call("email")}"])) == "Email ∙ Required" }

# The control's description and status.
expect("Email's input is described by its description") { attr("##{field.call("email")}", "aria-describedby") == "#{field.call("email")}-desc" }
expect("and is announced as required") { attr("##{field.call("email")}", "aria-required") == "true" }
expect("Username's input is described by its description, then its status") do
  attr("##{field.call("username")}", "aria-describedby") == "#{field.call("username")}-desc #{field.call("username")}-status"
end
expect("both ids are on the page, holding the description and the message") do
  text("##{field.call("username")}-desc") == "Letters, numbers and dashes." &&
    text("##{field.call("username")}-status") == "This username is already taken"
end
expect("an error marks the input invalid") { attr("##{field.call("username")}", "aria-invalid") == "true" }
expect("a warning does not") { attr("##{field.call("handle")}", "aria-invalid").nil? && attr("##{field.call("handle")}", "aria-describedby") == "#{field.call("handle")}-status" }
expect("the field stays Poetry's field, an error marking only its control") do
  attr("##{field.call("username")}-status", "data-type") == "error" &&
    js(%(document.getElementById(#{field.call("username").to_json}).closest('[data-slot="field"]').dataset.invalid)) == "true"
end

# The look: the label 14/20 medium in the foreground, the description 12/20 muted, 4px to the control.
look = js(<<~JS)
  (() => {
    const label = document.querySelector('label[for="#{field.call("email")}"]')
    const mark = label.querySelector('[data-mark="required"]')
    const desc = document.getElementById("#{field.call("email")}-desc")
    const input = document.getElementById("#{field.call("email")}")
    const s = getComputedStyle(label), m = getComputedStyle(mark), d = getComputedStyle(desc)
    return { label: [s.fontSize, s.lineHeight, s.fontWeight], mark: [m.fontSize, m.fontWeight], desc: [d.fontSize, d.lineHeight],
             flush: desc.getBoundingClientRect().top - label.getBoundingClientRect().bottom,
             gap: input.getBoundingClientRect().top - desc.getBoundingClientRect().bottom,
             same: m.color === d.color && s.color !== d.color }
  })()
JS
note("the label and its description", look)
expect("the label is 14/20 medium") { look["label"] == %w[14px 20px 500] }
expect("the mark and the description are 12px regular, one muted colour") { look["mark"] == %w[12px 400] && look["desc"] == %w[12px 20px] && look["same"] }
expect("the description sits right under the label, 4px above the control") { look["flush"].abs < 0.6 && (look["gap"] - 4).abs < 0.6 }
expect("the disabled label is dimmer than an enabled one") do
  js(%(getComputedStyle(document.querySelector('label[for="#{field.call("workspace")}"]')).color)) !=
    js(%(getComputedStyle(document.querySelector('label[for="#{field.call("email")}"]')).color))
end
expect("the lock icon draws 16px before the API key label's text") do
  js(%(((svg) => !!svg && svg.getBoundingClientRect().width === 16 && svg.getAttribute("aria-hidden") === "true")(document.querySelector('label[for="#{field.call("api-key")}"] > svg'))))
end

# The hidden label names its control and takes no space.
hidden = box.call(field.call("search"))
expect("the hidden label takes no space and the input is the field's top") do
  js(%(document.querySelector('label[for="#{field.call("search")}"]').getBoundingClientRect().width)) <= 1 &&
    (js(%(document.getElementById(#{field.call("search").to_json}).closest('[data-slot="field"]').getBoundingClientRect().top)) - hidden["top"]).abs < 0.6
end

# The info tip after the API key's label previews its help on keyboard focus.
tip = %(##{field.call("api-key")}-tip > [data-slot="tooltip-trigger"])
help = -> { js(%(((b) => b && b.hasAttribute("data-open") ? b.textContent.trim() : null)(document.getElementById("#{field.call("api-key")}-tip-content")))) }
expect("the info tip is named About API key") { attr(tip, "aria-label") == "About API key" }
expect("it sits outside the label") { js(%(document.querySelector(#{tip.to_json}).closest("label") === null)) }
focus "##{field.call("phone")}"
press "Tab"
wait 0.4
expect("Tab from the phone field reaches the info tip") { attr(":focus", "aria-label") == "About API key" }
expect("keyboard focus previews its help") { help.call == "Your API key can be found in the developer settings" }
press "Tab"
wait 0.4
expect("the next Tab reaches the API key's input and the help closes") { attr(":focus", "id") == field.call("api-key") && help.call.nil? }

# A hidden label's info tip takes no space until keyboard focus reaches it.
search_tip = "##{field.call("search")}-tip"
tip_flow = -> { js("getComputedStyle(document.querySelector(#{search_tip.to_json})).position") }
expect("the hidden label's info tip is out of the flow at rest") { tip_flow.call == "absolute" }
focus "##{field.call("api-key")}"
press "Tab"
wait 0.4
expect("Tab from the API key reaches it") { attr(":focus", "aria-label") == "About Search components" }
expect("and it shows, in the flow, above the search input") do
  shown = box.call("#{field.call("search")}-tip")
  shown["width"] >= 20 && shown["bottom"] <= box.call(field.call("search"))["top"] + 0.5
end
expect("previewing its help") do
  js(%(((b) => b && b.hasAttribute("data-open") ? b.textContent.trim() : null)(document.getElementById("#{field.call("search")}-tip-content")))) ==
    "Searches names, descriptions and keywords"
end
shot "hidden label's tip"
press "Tab"
wait 0.4
expect("the next Tab reaches the search input and the tip leaves the flow again") do
  attr(":focus", "id") == field.call("search") && tip_flow.call == "absolute"
end

# The attached status tucks 16px under its control, which is painted over it.
%w[username handle recovery].each do |name|
  js(%(void document.getElementById(#{field.call(name).to_json}).scrollIntoView({ block: "center" })))
  control = box.call(field.call(name))
  status = box.call("#{field.call(name)}-status")
  expect("#{name}'s status starts 16px above its control's bottom edge") { (control["bottom"] - status["top"] - 16).abs < 0.6 }
  expect("and its control is painted over it") do
    js(%(document.elementFromPoint(#{(control["left"] + control["right"]) / 2}, #{control["bottom"] - 4}).id)) == field.call(name) &&
      js(%(getComputedStyle(document.getElementById("#{field.call(name)}-status")).zIndex)) == "-1"
  end
end
cover = js(<<~JS)
  ((status) => {
    const s = getComputedStyle(status, "::before"), page = getComputedStyle(document.body).backgroundColor
    return { height: s.height, top: s.top, fill: s.backgroundColor === page, corner: s.borderBottomLeftRadius }
  })(document.getElementById("#{field.call("handle")}-status"))
JS
note("the cover under the control", cover)
expect("the status under the control is covered in the page's background, the control's height down to its bottom edge") do
  cover["height"] == "16px" && cover["top"] == "0px" && cover["fill"] && cover["corner"].to_f.positive?
end
expect("the status's text starts 8px under the control") do
  control = box.call(field.call("username"))
  js(%(((s) => { const range = document.createRange(); range.selectNodeContents(s); return range.getBoundingClientRect().top })(document.getElementById("#{field.call("username")}-status")))) - control["bottom"] >= 7.5
end

# The detached status sits under its control with its glyph.
bio = box.call(field.call("bio"))
bio_status = box.call("#{field.call("bio")}-status")
expect("the detached status sits 8px under the textarea") { (bio_status["top"] - bio["bottom"] - 8).abs < 0.6 }
expect("with its status glyph") { count(%(##{field.call("bio")}-status [data-slot="astryx-component-field-status-icon"])) == 1 }

# The form layout: the required default leaves the required mark off, and the labels share a column.
expect("a required mark shows outside a form layout") { visible?(%(label[for="#{field.call("email")}"] [data-mark="required"])) }
expect("inside a layout whose default is required, the required mark hides") do
  !visible?(%(label[for="#{field.call("display-name")}"] [data-mark="required"])) &&
    text(%(label[for="#{field.call("display-name")}"])) == "Display name"
end
expect("while its control stays aria-required") { attr("##{field.call("display-name")}", "aria-required") == "true" }
expect("and the exception, the optional field, keeps its mark") { visible?(%(label[for="#{field.call("website")}"] [data-mark="optional"])) }
columns = js(<<~JS)
  (() => {
    const at = (s) => document.querySelector(s).getBoundingClientRect()
    const a = at('label[for="#{field.call("display-name")}"]'), b = at('label[for="#{field.call("website")}"]')
    const c = at("##{field.call("display-name")}"), d = at("##{field.call("website")}"), e = at("##{field.call("website")}-desc")
    return { labels: a.left === b.left, controls: c.left === d.left, beside: c.left > a.right, desc: e.left === d.left && e.bottom <= d.top + 0.5 }
  })()
JS
note("the form layout's columns", columns)
expect("the two labels share the layout's label column, the controls the other") { columns["labels"] && columns["controls"] && columns["beside"] }
expect("the description sits in the control column, above the control") { columns["desc"] }

# The status a host's script sets (live_status: true): the values on the
# field's root are all a host writes.
root = ->(name) { %(document.getElementById(#{field.call(name).to_json}).closest('[data-slot="field"]')) }
live = lambda do |name, status, message = ""|
  js(<<~JS)
    (() => {
      const root = #{root.call(name)};
      root.setAttribute("data-community--astryx-component-field-message-value", #{message.to_json});
      root.setAttribute("data-community--astryx-component-field-status-value", #{status.to_json});
      return true;
    })()
  JS
end
boxes = ->(name) { js(%(document.querySelectorAll("##{field.call(name)}-status").length)) }
shows = lambda do |name, type, words, variant: "attached"|
  status = "##{field.call(name)}-status"
  boxes.call(name) == 1 && attr(status, "data-type") == type && attr(status, "data-variant") == variant && text(status) == words
end
invalid = ->(name) { js(%(#{root.call(name)}.dataset.invalid)) }
said = ->(kind) { js(%(document.querySelector('[data-poetry-announce-region="#{kind}"]')?.textContent ?? "")) }

handle = "##{field.call("handle")}"
expect("a live field carries its controller and the server's warning") do
  js(%(#{root.call("handle")}.getAttribute("data-controller"))) == "community--astryx-component-field" &&
    shows.call("handle", "warning", "This will be visible to others") && invalid.call("handle") == "false"
end
expect("a field without live_status: carries no controller and no template") do
  js(%(#{root.call("username")}.hasAttribute("data-controller"))) == false &&
    js(%(#{root.call("username")}.querySelectorAll("template").length)).zero?
end
live.call("handle", "error", "That handle is taken")
expect("an error written in shows its message in place of the warning") { soon.call { shows.call("handle", "error", "That handle is taken") } }
expect("the field and its input turn invalid, described by the message") do
  invalid.call("handle") == "true" && attr(handle, "aria-invalid") == "true" && attr(handle, "aria-describedby") == "#{field.call("handle")}-status"
end
expect("the message is announced assertively") { soon.call { said.call("assertive") == "That handle is taken" } }
expect("the error tucks under the input as the server's does") do
  control = box.call(field.call("handle"))
  status = box.call("#{field.call("handle")}-status")
  (control["bottom"] - status["top"] - 16).abs < 0.6
end
live.call("handle", "success", "That handle is free")
expect("a success swaps the message and takes aria-invalid off") do
  soon.call { shows.call("handle", "success", "That handle is free") } && invalid.call("handle") == "false" &&
    attr(handle, "aria-invalid").nil? && attr(handle, "aria-describedby") == "#{field.call("handle")}-status"
end
expect("and is announced politely") { soon.call { said.call("polite") == "That handle is free" } }
live.call("handle", "", "")
expect("clearing the status takes the message and the description away") do
  soon.call { boxes.call("handle").zero? } && attr(handle, "aria-describedby").nil? && attr(handle, "aria-invalid").nil? &&
    invalid.call("handle") == "false"
end
live.call("handle", "error")
expect("an error with no message marks the input invalid and shows no box") do
  soon.call { invalid.call("handle") == "true" } && attr(handle, "aria-invalid") == "true" && boxes.call("handle").zero? &&
    attr(handle, "aria-describedby").nil?
end
live.call("handle", "warning", "This will be visible to others")
expect("the server's warning comes back as it was") do
  soon.call { shows.call("handle", "warning", "This will be visible to others") } && attr(handle, "aria-invalid").nil? &&
    invalid.call("handle") == "false"
end

bio = "##{field.call("bio")}"
live.call("bio", "error", "Remove the link from your bio")
expect("a detached field shows the error under the textarea with its glyph") do
  soon.call { shows.call("bio", "error", "Remove the link from your bio", variant: "detached") } &&
    count(%(##{field.call("bio")}-status [data-slot="astryx-component-field-status-icon"])) == 1 &&
    attr(bio, "aria-invalid") == "true"
end
expect("8px under it, as the server draws it") do
  (box.call("#{field.call("bio")}-status")["top"] - box.call(field.call("bio"))["bottom"] - 8).abs < 0.6
end
live.call("bio", "", "")
expect("and clears it") { soon.call { boxes.call("bio").zero? } && attr(bio, "aria-invalid").nil? && attr(bio, "aria-describedby").nil? }
