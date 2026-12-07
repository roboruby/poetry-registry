# frozen_string_literal: true

# The card opens into the dialog, and the corner X over the photo is the
# light foreground in both schemes, as the original demo's text-zinc-50.
close = 'button[data-slot="motion-primitives-morphing-dialog-close"]'
# The X's colour as red, green and blue, whatever notation the page computes.
shade = lambda do
  js(%{(() => {
    const canvas = document.createElement("canvas");
    canvas.width = canvas.height = 1;
    const context = canvas.getContext("2d");
    context.fillStyle = getComputedStyle(document.querySelector('#{close}')).color;
    context.fillRect(0, 0, 1, 1);
    return Array.from(context.getImageData(0, 0, 1, 1).data).slice(0, 3);
  })()})
end

click 'button[data-slot="motion-primitives-morphing-dialog-trigger"]'
wait 0.5
expect("the card opens into the dialog") { visible?(close) }
expect("its X is light over the photo in the light scheme") { shade.call.all? { _1 >= 230 } }
shot "open-light"
js(%(document.documentElement.classList.add("dark")))
expect("and in the dark scheme") { shade.call.all? { _1 >= 230 } }
js(%(document.documentElement.classList.remove("dark")))
press "Escape"
wait 0.5
expect("Escape closes it") { !visible?(close) }
