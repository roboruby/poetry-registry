# frozen_string_literal: true

# The ring takes the face's own background, as the original's does: the
# controller writes the button's computed background into
# --magicui-pulsating-button-bg, the Subscribe button's chart-2 face
# included, and writes it again when the face changes. A button given
# pulse_color: keeps its own colour and has no controller. The proof runs
# with motion reduced, where the ring holds still, so the steps pause the
# pulse keyframe halfway on the Subscribe ring to read the colour it spreads.
buttons = %(Array.from(document.querySelectorAll('[data-slot="magicui-pulsating-button"]')))
written = lambda do |nth|
  js(%((() => { const button = #{buttons}[#{nth}]; return [button.style.getPropertyValue("--magicui-pulsating-button-bg"), getComputedStyle(button).backgroundColor]; })()))
end

expect("Get started rings in its own primary face") { written.call(0).then { |var, face| !var.empty? && var == face } }
expect("Subscribe rings in its chart-2 face, a class the host gave it") { written.call(2).then { |var, face| !var.empty? && var == face } }
expect("Subscribe's face is not the primary") { written.call(2)[1] != written.call(0)[1] }
expect("Go live, given pulse_color:, has no controller and keeps its colour") do
  js(%(!#{buttons}[3].hasAttribute("data-controller") && #{buttons}[3].style.getPropertyValue("--pulse-color") === "var(--destructive)"))
end

# The ring's shadow halfway through a pulse, beside the shadow the face's
# own colour at half strength makes.
halfway = js(<<~JS)
  (() => {
    const button = #{buttons}[2];
    const ring = button.querySelector('[data-slot="magicui-pulsating-button-ring"]');
    ring.style.animation = "community-magicui-pulsating-button-pulse 1.5s linear -0.75s paused";
    const shadow = getComputedStyle(ring).boxShadow;
    ring.style.animation = "";
    const sample = document.createElement("div");
    sample.style.boxShadow = `0 0 0 8px color-mix(in oklab, ${getComputedStyle(button).backgroundColor} 50%, transparent)`;
    document.body.append(sample);
    const expected = getComputedStyle(sample).boxShadow;
    sample.remove();
    return [shadow, expected];
  })()
JS
note("Subscribe's ring halfway, and the face at half strength", halfway)
expect("halfway, the Subscribe ring spreads 8 px in its face's colour at half strength") { halfway[0] == halfway[1] }

js(%(#{buttons}[2].classList.replace("bg-chart-2", "bg-destructive")))
wait 0.2
expect("a new face class is read again") do
  written.call(2).then { |var, face| var == face && face == js(%(getComputedStyle(#{buttons}[3]).backgroundColor)) }
end
