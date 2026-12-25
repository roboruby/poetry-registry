# frozen_string_literal: true

# The message box keeps the original's four rows: it has no resize handle
# and does not grow as lines are typed into it, scrolling inside instead.
box = 'textarea[name="contact[message]"]'
measure = lambda do
  js(%{(() => {
    const box = document.querySelector('#{box}');
    const style = getComputedStyle(box);
    const frame = parseFloat(style.paddingTop) + parseFloat(style.paddingBottom) +
      parseFloat(style.borderTopWidth) + parseFloat(style.borderBottomWidth);
    return { height: box.getBoundingClientRect().height, rows: (box.getBoundingClientRect().height - frame) / parseFloat(style.lineHeight),
             resize: style.resize, sizing: style.fieldSizing, overflowing: box.scrollHeight > box.clientHeight };
  })()})
end

empty = measure.call
note("the empty message box", empty)
expect("the empty message box is four rows tall") { (empty["rows"] - 4).abs < 0.1 }
expect("it has no resize handle") { empty["resize"] == "none" }
expect("it does not size to its content") { empty["sizing"] == "fixed" }

focus box
%w[One Two Three Four Five Six Seven].each do |line|
  type line
  press "Enter"
end
full = measure.call
expect("seven typed lines leave it four rows tall") { (full["height"] - empty["height"]).abs < 0.5 }
expect("and the lines past the fourth scroll inside it") { full["overflowing"] }

# Every country picker's trigger ends in the original's one small
# chevron-down, after the flag and dialling code: the Combobox's own double
# chevron is not drawn. Picking another country leaves the chevron in place.
trigger = '[data-slot="combobox-trigger"][id$="-manifest-country"]'
marks = lambda do
  js(%{(() => Array.from(document.querySelectorAll('#{trigger}')).map((trigger) => {
    const shown = Array.from(trigger.querySelectorAll("svg")).filter((svg) => svg.getBoundingClientRect().width > 0);
    const value = trigger.querySelector('[data-slot="combobox-value"]');
    const mark = shown[0]?.getBoundingClientRect();
    return { value: value.textContent.trim(), shown: shown.length, own: getComputedStyle(trigger.querySelector(":scope > svg")).display,
             slotted: shown[0]?.parentElement === value.parentElement, width: mark?.width,
             after: mark ? mark.left - value.getBoundingClientRect().right : null };
  }))()})
end

rest = marks.call
note("the country triggers", rest)
expect("the demo's three forms each have a country picker") { rest.size == 3 }
expect("each trigger draws one mark, the slotted chevron-down") { rest.all? { _1["shown"] == 1 && _1["slotted"] } }
expect("the Combobox's own double chevron is not drawn") { rest.all? { _1["own"] == "none" } }
expect("the chevron is 14px, 6px after the dialling code") { rest.all? { (_1["width"] - 14).abs < 0.5 && (_1["after"] - 6).abs < 0.5 } }

click trigger
type "fra"
press "Enter"
picked = marks.call.first
note("the first trigger after France is picked", picked)
expect("picking France shows its flag and code") { picked["value"].end_with?("+33") }
expect("and the one chevron still follows them") { picked["shown"] == 1 && picked["slotted"] && (picked["after"] - 6).abs < 0.5 }
