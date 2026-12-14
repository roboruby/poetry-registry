# frozen_string_literal: true

# The demo's croppers driven the way a person would: the first box, a drag
# of the box and of a corner handle (the square held), the arrow keys on
# the box and on a handle, a new box drawn outside the old one, Reset,
# Apply and its PNG, the way back to the file field, a file chosen in the
# field, the page's own command buttons, the round box, and a PNG drawn
# smaller to fit the size limit. Every state that follows an event is
# polled until it holds.
soon = lambda do |seconds = 3, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
part = ->(root, name) { %(#{root} [data-slot="kibo-ui-image-crop-#{name}"]) }
# An element's box in the window, after bringing its cropper into view.
rect = lambda do |selector|
  js("(() => { const e = document.querySelector(#{selector.to_json}); if (!e) return null; const r = e.getBoundingClientRect(); return [r.x, r.y, r.width, r.height]; })()")
end
into_view = ->(root) { js("void document.querySelector(#{root.to_json}).scrollIntoView({ block: 'center' })") || sleep(0.2) }
# The box against the image: [left, top, width, height] in pixels.
crop = lambda do |root|
  image = rect.(part.(root, "image"))
  box = rect.(part.(root, "selection"))
  image && box && [ box[0] - image[0], box[1] - image[1], box[2], box[3] ]
end
near = ->(a, b, slack = 1) { a && b && (a - b).abs <= slack }
drag = lambda do |x, y, dx, dy|
  @page.mouse.move(x: x, y: y)
  @page.mouse.down
  @page.mouse.move(x: x + dx, y: y + dy, steps: 8)
  @page.mouse.up
  sleep 0.2
end
shifted = lambda do |key|
  @page.keyboard.hold(:shift) { @page.keyboard.type(key) }
  sleep 0.2
end
events = ->(id, type) { js("window.kiboCropEvents.filter((e) => e[0] === #{id.to_json} && e[1] === #{type.to_json})") }
state = ->(root) { attr(root, "data-state") }

js(<<~JS)
  (() => {
    window.kiboCropEvents = [];
    for (const type of ["change", "complete", "crop", "error"]) {
      document.addEventListener(`community--kibo-ui-image-crop:${type}`, (event) => window.kiboCropEvents.push([event.target.id, type, event.detail]));
    }
    return true;
  })()
JS

root = "#kibo-ui-image-crop-image"
into_view.(root)
expect("the photo's box is placed once it loads") { soon.call(8) { crop.(root) && crop.(root)[2].positive? } }
first = crop.(root)
image = rect.(part.(root, "image"))
expect("the first box is a square the image's full height, centred") do
  near.(first[3], image[3]) && near.(first[2], first[3]) && near.(first[0], (image[2] - first[2]) / 2) && near.(first[1], 0)
end
expect("the box is a named group in the Tab order") do
  attr(part.(root, "selection"), "role") == "group" && attr(part.(root, "selection"), "tabindex") == "0" &&
    attr(part.(root, "selection"), "aria-label").to_s.include?("arrow keys")
end
expect("with an aspect only the four corner handles show") { count(part.(root, "handle")) == 4 }

box = rect.(part.(root, "selection"))
drag.(box[0] + (box[2] / 2), box[1] + (box[3] / 2), -40, 20)
moved = crop.(root)
expect("a drag inside the box moves it 40px left, held at the image's top") { near.(moved[0], first[0] - 40) && near.(moved[1], 0) }
expect("the drag dispatches change and then complete with the box in pixels and percents") do
  soon.call do
    done = events.("kibo-ui-image-crop-image", "complete").last&.dig(2)
    events.("kibo-ui-image-crop-image", "change").any? && done && done.dig("crop", "unit") == "px" &&
      near.(done.dig("crop", "x"), moved[0]) && done.dig("percentCrop", "unit") == "%"
  end
end

corner = rect.(%(#{part.(root, "handle")}[data-ord="se"]))
drag.(corner[0] + (corner[2] / 2), corner[1] + (corner[3] / 2), -60, -40)
resized = crop.(root)
expect("a drag on the bottom right handle shrinks the box by 60px and keeps it square") do
  near.(resized[2], moved[2] - 60) && near.(resized[2], resized[3]) && near.(resized[0], moved[0])
end

focus part.(root, "selection")
press "ArrowRight"
expect("ArrowRight on the focused box moves it 1px") { soon.call { near.(crop.(root)[0], resized[0] + 1, 0.3) } }
shifted.call(:right)
expect("Shift+ArrowRight moves it 10px") { soon.call { near.(crop.(root)[0], resized[0] + 11, 0.3) } }
press "ArrowDown"
expect("ArrowDown moves it 1px down") { soon.call { near.(crop.(root)[1], resized[1] + 1, 0.3) } }
nudged = crop.(root)
focus %(#{part.(root, "handle")}[data-ord="se"])
press "ArrowLeft"
expect("ArrowLeft on the bottom right handle narrows the box by 1px, still square") do
  soon.call { near.(crop.(root)[2], nudged[2] - 1, 0.3) && near.(crop.(root)[3], nudged[3] - 1, 0.3) }
end

into_view.(root)
image = rect.(part.(root, "image"))
drag.(image[0] + image[2] - 60, image[1] + 20, 40, 30)
expect("a drag outside the box draws a new square box from where it began") do
  drawn = crop.(root)
  near.(drawn[0], image[2] - 60) && near.(drawn[1], 20) && near.(drawn[2], 40) && near.(drawn[3], 40)
end

click %(#{part.(root, "reset")})
expect("Reset puts the first box back") { soon.call { crop.(root).zip(first).all? { |a, b| near.(a, b) } } }

click %(#{part.(root, "apply")})
expect("Apply dispatches crop with a PNG data URL") do
  soon.call { events.("kibo-ui-image-crop-image", "crop").last&.dig(2, "dataUrl").to_s.start_with?("data:image/png;base64,") }
end
expect("and shows the cropped result, a square the size the box was shown, in place of the surface") do
  soon.call do
    size = js(%((() => { const i = document.querySelector('#{part.(root, "result")} img'); return i && i.complete ? [i.naturalWidth, i.naturalHeight] : null; })()))
    state.(root) == "cropped" && size && near.(size[0], first[2].floor, 1) && size[0] == size[1] && !visible?(part.(root, "content"))
  end
end
expect("Apply and Reset hide, and focus moves to the button back to the field") do
  !visible?(part.(root, "apply")) && !visible?(part.(root, "reset")) && visible?(part.(root, "clear")) &&
    attr(part.(root, "clear"), "aria-label") == "Start over" && active.include?("kibo-ui-image-crop-clear")
end
click part.(root, "clear")
expect("the X goes back to the file field, with focus on it") do
  soon.call { state.(root) == "empty" && visible?(part.(root, "picker")) && active.include?("kibo-ui-image-crop-picker") }
end

default = "#kibo-ui-image-crop-default"
expect("the default cropper opens on its file field alone") do
  state.(default) == "empty" && visible?(part.(default, "picker")) && !visible?(part.(default, "content")) &&
    !visible?(part.(default, "actions"))
end
into_view.(default)
js(<<~JS)
  (() => {
    const canvas = document.createElement("canvas");
    canvas.width = 600;
    canvas.height = 400;
    const context = canvas.getContext("2d");
    context.fillStyle = "#3b82f6";
    context.fillRect(0, 0, 600, 400);
    context.fillStyle = "#facc15";
    context.fillRect(200, 100, 200, 200);
    const bytes = Uint8Array.from(atob(canvas.toDataURL("image/png").split(",")[1]), (c) => c.charCodeAt(0));
    const transfer = new DataTransfer();
    transfer.items.add(new File([bytes], "chosen.png", { type: "image/png" }));
    const field = document.querySelector('#{part.(default, "picker")}');
    field.files = transfer.files;
    field.dispatchEvent(new Event("change", { bubbles: true }));
    return true;
  })()
JS
expect("a chosen file loads into the surface and its box is placed, a square the image's full height") do
  soon.call(5) do
    placed = crop.(default)
    chosen = rect.(part.(default, "image"))
    state.(default) == "cropping" && placed && chosen && near.(placed[3], chosen[3]) && near.(placed[2], placed[3]) &&
      near.(chosen[2] / chosen[3], 1.5, 0.02)
  end
end
expect("placing the first box dispatches complete") { soon.call { events.("kibo-ui-image-crop-default", "complete").any? } }
expect("the hidden input is empty before Apply") { value(%(#{default} input[name="avatar"])) == "" }
click part.(default, "apply")
expect("Apply writes the PNG into the hidden input for a form") do
  soon.call { value(%(#{default} input[name="avatar"])).to_s.start_with?("data:image/png;base64,") }
end

custom = "#kibo-ui-image-crop-custom"
into_view.(custom)
expect("the page's own buttons sit under the surface") { soon.call(8) { visible?(text: "Apply Crop") && crop.(custom)&.dig(2).to_f.positive? } }
click text: "Apply Crop"
expect("its Apply Crop command crops and shows the result") do
  soon.call { state.(custom) == "cropped" && events.("kibo-ui-image-crop-custom", "crop").any? }
end
expect("while the result shows, Apply Crop and Reset hide and Start Over stays") do
  !visible?(text: "Apply Crop") && !visible?(text: "Reset") && visible?(text: "Start Over")
end
click text: "Start Over"
expect("its Start Over command goes back to the file field") { soon.call { state.(custom) == "empty" && visible?(part.(custom, "picker")) } }

circular = "#kibo-ui-image-crop-circular"
into_view.(circular)
expect("the round cropper draws its box and its dimmed outside as circles") do
  soon.call(8) do
    radii = js(%((() => ["selection", "shade"].map((name) => getComputedStyle(document.querySelector('#{circular} [data-slot="kibo-ui-image-crop-' + name + '"]')).borderRadius))()))
    crop.(circular)&.dig(2).to_f.positive? && radii == [ "50%", "50%" ]
  end
end
js(%(document.querySelector('#{circular}').setAttribute("data-community--kibo-ui-image-crop-max-image-size-value", "6000")))
click part.(circular, "apply")
expect("with a 6000 byte limit, Apply draws the PNG smaller until it fits") do
  soon.call do
    url = events.("kibo-ui-image-crop-circular", "crop").last&.dig(2, "dataUrl").to_s
    data = url.split(",", 2).last.to_s
    size = js(%((() => { const i = document.querySelector('#{part.(circular, "result")} img'); return i && i.complete ? i.naturalWidth : null; })()))
    url.start_with?("data:image/png") && ((data.length * 3) / 4) - data.count("=") <= 6000 && size && size < 270
  end
end
expect("the round result is drawn round") do
  js(%(getComputedStyle(document.querySelector('#{part.(circular, "result")} img')).borderRadius)) != "0px"
end
expect("no error was dispatched") { js("window.kiboCropEvents.filter((e) => e[1] === 'error').length").zero? }
