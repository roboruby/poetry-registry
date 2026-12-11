# frozen_string_literal: true

# Focus in a field draws the ring and deepens the border on its frame,
# typing works in the input and the textarea, an invalid field keeps its
# destructive border, and under the probe's reduced motion the blobs hold still.
frame = ->(id) { %{document.getElementById("#{id}").closest('[data-slot="cult-ui-halo-input"]')} }
surface = ->(id) { %{#{frame.call(id)}.querySelector('[data-slot="cult-ui-halo-input-surface"]')} }
style = ->(id, property) { js(%{getComputedStyle(#{surface.call(id)}).#{property}}) }
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

expect("three frames render, each with its blobs") do
  count('[data-slot="cult-ui-halo-input"]') == 3 &&
    count('[data-slot="cult-ui-halo-input-blob-primary"]') == 3 &&
    count('[data-slot="cult-ui-halo-input-blob-secondary"]') == 3
end
expect("the single line is Poetry's input and the multiline Poetry's textarea") do
  js(%{document.getElementById("halo-input-name").tagName}) == "INPUT" &&
    js(%{document.getElementById("halo-input-notes").tagName}) == "TEXTAREA"
end
expect("the field wears no border or ring of its own") do
  js(%{getComputedStyle(document.getElementById("halo-input-name")).borderTopWidth}) == "0px"
end

rest_border = style.call("halo-input-name", "borderTopColor")
rest_shadow = style.call("halo-input-name", "boxShadow")
focus "#halo-input-name"
expect("focus changes the frame's border colour") do
  within.call(2) { style.call("halo-input-name", "borderTopColor") != rest_border }
end
expect("focus draws the ring on the frame") do
  within.call(2) { style.call("halo-input-name", "boxShadow") != rest_shadow }
end
type("Ada Lovelace")
expect("the input takes text") { value("#halo-input-name") == "Ada Lovelace" }

focus "#halo-input-notes"
type("First line")
expect("the textarea takes text") { value("#halo-input-notes") == "First line" }

expect("an invalid field carries aria-invalid and a destructive border") do
  attr("#halo-input-email", "aria-invalid") == "true" &&
    js(%{#{frame.call("halo-input-email")}.dataset.invalid}) == "true" &&
    style.call("halo-input-email", "borderTopColor") != style.call("halo-input-name", "borderTopColor")
end

expect("under reduced motion the blobs have no animation") do
  js(%{Array.from(document.querySelectorAll('[data-slot="cult-ui-halo-input-blob-primary"], [data-slot="cult-ui-halo-input-blob-secondary"]')).every((el) => getComputedStyle(el).animationName === "none")})
end
