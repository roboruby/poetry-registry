# frozen_string_literal: true

# The default zoom: a click on the image opens the dialog and the copy
# reaches its zoomed box, Escape flies it back; Tab shows the zoom button,
# Enter zooms and Escape returns focus to it; a turn of the wheel zooms
# out and a pinch does not. The margin zoom keeps 100px clear and a click
# on the backdrop closes it. The black backdrop, and the unzoom button. A
# script that writes the value zooms with no event, and a root the server
# renders zoomed opens as it connects. Every state that follows an event
# is polled until it holds.
soon = lambda do |seconds = 3, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
root = ->(name) { "#kibo-ui-image-zoom-#{name}" }
part = ->(name, slot) { %(#{root.(name)} [data-slot="kibo-ui-image-zoom-#{slot}"]) }
picture = ->(name) { "#{part.(name, "content")} img" }
modal = ->(name) { js(%(document.querySelector('#{part.(name, "dialog")}').matches(":modal"))) }
closed = lambda do |name|
  js(<<~JS)
    (() => {
      const zoom = document.querySelector('#{root.(name)}');
      if (!zoom) return false;
      const dialog = zoom.querySelector('[data-slot="kibo-ui-image-zoom-dialog"]');
      const content = zoom.querySelector('[data-slot="kibo-ui-image-zoom-content"]');
      return !dialog.open && !zoom.hasAttribute("data-zoomed") && getComputedStyle(content).visibility === "visible";
    })()
  JS
end
# The zoomed copy against the box the window allows: the photo is 1200 by
# 800, never drawn past that, centred, with the margin clear on every side.
fits = lambda do |name, margin|
  js(<<~JS)
    (() => {
      const box = document.querySelector('#{part.(name, "image")}').getBoundingClientRect();
      const fit = Math.min((innerWidth - #{margin * 2}) / 1200, (innerHeight - #{margin * 2}) / 800);
      const width = fit > 1 ? 1200 : 1200 * fit;
      const near = (a, b) => Math.abs(a - b) < 1.5;
      return near(box.width, width) && near(box.height, width * 2 / 3) &&
        near(box.left + box.width / 2, innerWidth / 2) && near(box.top + box.height / 2, innerHeight / 2);
    })()
  JS
end
# The focused element's slot, its zoom's id and its whole name.
focused = lambda do
  js(%((() => { const element = document.activeElement; return [element?.getAttribute("data-slot"), element?.closest('[data-slot="kibo-ui-image-zoom"]')?.id, element?.getAttribute("aria-label")]; })()))
end
on_zoom_button = -> { focused.call == [ "kibo-ui-image-zoom-button", "kibo-ui-image-zoom-default", "Expand image: Mountain ridge above the clouds" ] }
zoomed_value = ->(name) { attr(root.(name), "data-community--kibo-ui-image-zoom-zoomed-value") }
js(<<~JS)
  (() => {
    window.kiboZoomChanges = [];
    document.addEventListener("community--kibo-ui-image-zoom:change", (event) => window.kiboZoomChanges.push([event.target.id, event.detail.zoomed]));
    return true;
  })()
JS
changes = -> { js("window.kiboZoomChanges") }
wheel = ->(modifiers) { @page.command("Input.dispatchMouseEvent", type: "mouseWheel", x: 20, y: 20, deltaX: 0, deltaY: 120, modifiers: modifiers) }

expect("each image is found once it has loaded") { soon.call { %w[default backdrop margin].all? { attr(root.(_1), "data-found") == "" } } }
expect("the zoom button is named after the image") do
  attr(part.("default", "button"), "aria-label") == "Expand image: Mountain ridge above the clouds"
end

click picture.("default")
expect("a click on the image opens the dialog as a modal") { soon.call { modal.("default") } }
expect("and the copy reaches the middle of the window at the photo's size or the window's") { soon.call { fits.("default", 0) } }
expect("over the background colour with a 12px blur") do
  soon.call { js(%((() => { const overlay = document.querySelector('#{part.("default", "overlay")}'); return overlay.dataset.state === "visible" && getComputedStyle(overlay).backdropFilter === "blur(12px)"; })())) }
end
expect("the image in its place is hidden meanwhile") { js(%(getComputedStyle(document.querySelector('#{part.("default", "content")}')).visibility)) == "hidden" }
expect("focus moves to the unzoom button") { soon.call { active.include?("Minimize image") } }
expect("the zoomed value is true and change said { zoomed: true }") do
  soon.call { zoomed_value.("default") == "true" && changes.call.last == [ "kibo-ui-image-zoom-default", true ] }
end
expect("the page does not scroll while zoomed") { js("getComputedStyle(document.body).overflow") == "hidden" }

press "Escape"
expect("Escape flies it back and closes the dialog") { soon.call { closed.("default") } }
expect("change said { zoomed: false } and the page scrolls again") do
  changes.call.last == [ "kibo-ui-image-zoom-default", false ] && zoomed_value.("default") == "false" &&
    js("getComputedStyle(document.body).overflow") != "hidden"
end

js(%(void document.querySelector('#{root.("default")}').scrollIntoView({ block: "center" })))
wait 0.3
click text: "Default"
press "Tab"
expect("Tab reaches the zoom button") { soon.call { on_zoom_button.call } }
expect("which shows as a 40px circle at the image's top right") do
  soon.call do
    js(<<~JS)
      (() => {
        const button = document.querySelector('#{part.("default", "button")}').getBoundingClientRect();
        const image = document.querySelector('#{picture.("default")}').getBoundingClientRect();
        return button.width === 40 && button.height === 40 && Math.abs(image.right - 10 - button.right) < 1 && Math.abs(image.top + 10 - button.top) < 1;
      })()
    JS
  end
end
press "Enter"
expect("Enter zooms") { soon.call { modal.("default") && fits.("default", 0) } }
expect("and focus is on the unzoom button") { soon.call { active.include?("Minimize image") } }
press "Escape"
expect("Escape closes it and returns focus to the zoom button") do
  soon.call { closed.("default") && on_zoom_button.call }
end

click picture.("default")
expect("zoomed again by a click") { soon.call { modal.("default") && fits.("default", 0) } }
wait 0.3
wheel.call(2)
wait 0.4
expect("a pinch (the wheel with Control) leaves it zoomed") { modal.("default") }
wheel.call(0)
expect("a turn of the wheel zooms out") { soon.call { closed.("default") } }
expect("and says so") { changes.call.last == [ "kibo-ui-image-zoom-default", false ] }

click picture.("margin")
expect("the margin zoom keeps 100px clear round the copy") { soon.call { modal.("margin") && fits.("margin", 100) } }
@page.mouse.click(x: 20, y: 20)
expect("a click on the backdrop zooms out") { soon.call { closed.("margin") } }

click picture.("backdrop")
expect("the custom backdrop is black at 80%") do
  soon.call { js(%(getComputedStyle(document.querySelector('#{part.("backdrop", "overlay")}')).backgroundColor)).match?(%r{\A(oklab\(0 0 0 / 0\.8\)|rgba\(0, 0, 0, 0\.8\))\z}) }
end
click part.("backdrop", "close")
expect("the unzoom button zooms out") { soon.call { closed.("backdrop") } }

said = changes.call.size
js(%(void document.querySelector('#{root.("default")}').setAttribute("data-community--kibo-ui-image-zoom-zoomed-value", "true")))
expect("a script that writes the value zooms") { soon.call { modal.("default") && fits.("default", 0) } }
js(%(void document.querySelector('#{root.("default")}').setAttribute("data-community--kibo-ui-image-zoom-zoomed-value", "false")))
expect("and unzooms") { soon.call { closed.("default") } }
expect("with no change event either way") { changes.call.size == said }

# The demo's first zoom as the server renders it, given zoomed: true.
js(<<~JS)
  void fetch(location.href).then((response) => response.text()).then((html) => {
    const zoom = new DOMParser().parseFromString(html, "text/html").querySelector("#{root.("default")}");
    zoom.id = "kibo-ui-image-zoom-server";
    zoom.setAttribute("data-community--kibo-ui-image-zoom-zoomed-value", "true");
    for (const element of zoom.querySelectorAll("[id]")) element.id = `${element.id}-server`;
    for (const element of zoom.querySelectorAll("[aria-labelledby]")) element.setAttribute("aria-labelledby", `${element.getAttribute("aria-labelledby")}-server`);
    document.querySelector("#{root.("default")}").after(document.importNode(zoom, true));
  })
JS
# The fetch and the copy's image can be slow while other proofs run.
expect("a zoom the server renders zoomed opens as it connects") { soon.call(10) { js(%(!!document.querySelector("#kibo-ui-image-zoom-server"))) && modal.("server") && fits.("server", 0) } }
expect("and says nothing") { changes.call.size == said }
press "Escape"
expect("Escape closes it") { soon.call { closed.("server") && zoomed_value.("server") == "false" } }
js(%(void document.querySelector("#kibo-ui-image-zoom-server").remove()))
