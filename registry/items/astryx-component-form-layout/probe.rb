# frozen_string_literal: true

# The layout does its work in geometry, which the screenshot shows at one
# width only. The probe measures it in the window it runs in: wider than
# 480px the settings form's labels share one column beside their controls,
# each label's text level with its control's text; at 480px and below
# (script/probe --width 390) each label stacks above its control. The
# city, state and ZIP row is three equal columns at either width.
labels_form = '[data-slot="astryx-component-form-layout"][data-direction="horizontal-labels"]'

rows = js(<<~JS)
  Array.from(document.querySelectorAll('#{labels_form} > [data-slot="field"]')).map((field) => {
    const label = field.querySelector(':scope > [data-slot="field-label"]').getBoundingClientRect()
    const control = field.querySelector(':scope > [data-slot="field-label"] + *').getBoundingClientRect()
    return { label: field.querySelector(':scope > [data-slot="field-label"]').textContent.trim(),
             label_left: label.left, label_right: label.right, label_top: label.top, label_bottom: label.bottom,
             label_middle: label.top + label.height / 2, control_left: control.left, control_top: control.top,
             control_middle: control.top + control.height / 2 }
  })
JS
width = js("window.innerWidth")
note "the window's width", width
expect("the settings form lays out its four fields") { rows.size == 4 }

if width > 480
  expect("every control starts past the widest label") do
    rows.map { _1["control_left"] }.min > rows.map { _1["label_right"] }.max
  end
  expect("the controls share one left edge") { rows.map { _1["control_left"] }.uniq.size == 1 }
  expect("the labels share one left edge") { rows.map { _1["label_left"] }.uniq.size == 1 }
  expect("the column between them is 16px past the widest label") do
    (rows.first["control_left"] - rows.map { _1["label_right"] }.max - 16).abs < 1
  end
  [ "Display Name", "Email", "Timezone" ].each do |name|
    row = rows.find { _1["label"] == name }
    expect("#{name}'s label is level with its control's text") { (row["label_middle"] - row["control_middle"]).abs < 2 }
  end
  bio = js(<<~JS)
    (() => {
      const field = document.querySelector('#{labels_form} > [data-slot="field"]:has(textarea)')
      const box = (slot) => field.querySelector(`:scope > ${slot}`).getBoundingClientRect()
      const label = box('[data-slot="field-label"]'), hint = box('[data-slot="field-description"]'), area = box('textarea')
      return { hint_left: hint.left, area_left: area.left, hint_bottom: hint.bottom, area_top: area.top,
               label_middle: label.top + label.height / 2, hint_middle: hint.top + hint.height / 2 }
    })()
  JS
  expect("Bio's hint sits above its textarea, in the control column") do
    bio["hint_left"] == bio["area_left"] && bio["hint_bottom"] <= bio["area_top"]
  end
  expect("Bio's label is level with its hint's first line") { (bio["label_middle"] - bio["hint_middle"]).abs < 2 }
else
  expect("each label sits above its control") { rows.all? { _1["label_bottom"] <= _1["control_top"] } }
  expect("each label starts at its control's left edge") { rows.all? { (_1["label_left"] - _1["control_left"]).abs < 1 } }
end

tops = js(<<~JS)
  (() => {
    const row = document.querySelector('[data-slot="astryx-component-form-layout"][data-direction="horizontal"]')
    return Array.from(row.querySelectorAll(':scope > [data-slot="field"]')).map((field) => ({
      hint: !!field.querySelector('[data-slot="field-description"]'),
      top: field.querySelector('[data-slot="field-label"]').getBoundingClientRect().top }))
  })()
JS
expect("in a row where one field has a hint and its neighbour has none, both labels' tops are equal") do
  tops.size == 2 && tops.map { _1["hint"] }.uniq.size == 2 && (tops[0]["top"] - tops[1]["top"]).abs < 0.5
end

widths = js(<<~JS)
  Array.from(document.querySelectorAll('[data-slot="astryx-component-form-layout"][data-direction="horizontal"]')[1]
    .querySelectorAll(':scope > [data-slot="field"]')).map((field) => Math.round(field.getBoundingClientRect().width * 10) / 10)
JS
note "the city, state and ZIP widths", widths
expect("city, state and ZIP are three equal columns") { widths.size == 3 && widths.uniq.size == 1 }
