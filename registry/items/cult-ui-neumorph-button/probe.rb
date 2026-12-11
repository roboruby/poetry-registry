# frozen_string_literal: true

# Eighteen buttons rest with the item's own faces and shadows. With motion
# on, hovering an enabled button grows it past 1.02 on its spring, settles
# at 1.02 and lightens its face; holding the pointer down shrinks it below
# 1 while the hover face stays; letting go grows it back. Focus from the
# keyboard keeps the theme's ring beside the button's own shadows. A
# disabled button takes no click and keeps its size under the pointer;
# the loading button is disabled, busy, shows its spinner and dims its
# label. Under reduced motion a hovered button keeps its size while its
# face still changes.
root = '[data-slot="cult-ui-neumorph-button"]'
animate = "#neumorph-animate-default"
primary = "#neumorph-animate-primary"
disabled = "#neumorph-disabled-primary"
loading = "#neumorph-loading"

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
style = ->(selector, property) { js(%{getComputedStyle(document.querySelector("#{selector}")).#{property}}) }
scale = lambda do |selector|
  value = style.call(selector, "scale")
  value == "none" ? 1.0 : value.to_f
end
motion = lambda do |setting|
  @page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: setting } ])
end
# Rests the pointer on the page's first heading, away from every button.
away = -> { hover "h2" }

expect("eighteen neumorph buttons render, each Poetry's button") do
  count(root) == 18 && js(%{Array.from(document.querySelectorAll('#{root}')).every((el) => el.classList.contains("cn-button"))})
end
expect("the default face rests dark brown with an inset edge and a glow") do
  style.call(animate, "backgroundColor") == "rgb(54, 50, 47)" &&
    style.call(animate, "boxShadow").include?("inset") && style.call(animate, "boxShadow").include?("rgba(58, 33, 8, 0.58)")
end
expect("the secondary face rests white with its grey border") do
  js(%{(() => { const el = document.querySelectorAll('#{root}[data-intent="secondary"]')[0]; const s = getComputedStyle(el);
        return [s.backgroundColor, s.borderTopWidth, s.borderTopColor].join(" | "); })()}) ==
    "rgb(255, 255, 255) | 1px | rgb(224, 224, 224)"
end
expect("medium is upper case, small and large are not") do
  js(%{Array.from(document.querySelectorAll('#{root}')).slice(4, 7).map((el) => getComputedStyle(el).textTransform).join(" ")}) ==
    "none uppercase none"
end

motion.call("no-preference")
away.call
js(%{void document.querySelector("#{animate}").scrollIntoView({ block: "center" })})
sleep 0.2
# Samples the button's scale every frame for 0.8 s from here on.
js(<<~JS)
  (() => {
    const el = document.querySelector("#{animate}");
    window.neumorphPeak = 1;
    const start = performance.now();
    const sample = () => {
      const value = getComputedStyle(el).scale;
      window.neumorphPeak = Math.max(window.neumorphPeak, value === "none" ? 1 : parseFloat(value));
      if (performance.now() - start < 800) requestAnimationFrame(sample);
    };
    requestAnimationFrame(sample);
    return true;
  })()
JS
hover animate
expect("with motion on, hovering grows the button past 1.02 (the spring overshoots)") do
  within.call(2) { js("window.neumorphPeak") > 1.022 }
end
note("its peak scale", js("window.neumorphPeak"))
expect("then it settles at 1.02") { within.call(3) { (scale.call(animate) - 1.02).abs < 0.001 } }
expect("and its face lightens to the hover colour") { within.call(1) { style.call(animate, "backgroundColor") == "rgb(74, 69, 66)" } }

@page.mouse.down
expect("holding the pointer down shrinks it below its size") { within.call(1) { scale.call(animate) < 0.99 } }
expect("while pressed under the pointer the hover face stays, as in the original") do
  style.call(animate, "backgroundColor") == "rgb(74, 69, 66)"
end
@page.mouse.up
expect("letting go grows it back to 1.02") { within.call(3) { (scale.call(animate) - 1.02).abs < 0.001 } }

away.call
expect("leaving it returns it to its size and its resting face") do
  within.call(3) { (scale.call(animate) - 1).abs < 0.001 && style.call(animate, "backgroundColor") == "rgb(54, 50, 47)" }
end

js(%{void document.querySelector("#{animate}").focus()})
press "Tab"
expect("Tab moves focus to the next button") { js(%{document.activeElement === document.querySelector("#{primary}")}) }
expect("the focused button wears the theme's ring beside its own edge and glow") do
  within.call(1) do
    shadow = style.call(primary, "boxShadow")
    shadow.include?("inset") && shadow.include?("rgba(28, 100, 242, 0.58)") && shadow.match?(/0px 0px 0px [1-9]/)
  end
end

js(<<~JS)
  (() => {
    window.neumorphDisabledClicks = 0;
    document.addEventListener("click", (event) => {
      if (event.target.closest("#{disabled}")) window.neumorphDisabledClicks++;
    }, true);
    return true;
  })()
JS
click disabled
expect("a disabled button takes no click") { js("window.neumorphDisabledClicks").zero? }
expect("it is paler, flat, half opaque and shows it will not act") do
  style.call(disabled, "backgroundColor") == "rgb(159, 195, 245)" && style.call(disabled, "opacity") == "0.5" &&
    style.call(disabled, "cursor") == "not-allowed" && !style.call(disabled, "boxShadow").include?("inset")
end
wait 0.4
expect("and it keeps its size under the pointer") { (scale.call(disabled) - 1).abs < 0.001 }

expect("the loading button is disabled and busy") do
  !attr(loading, "disabled").nil? && attr(loading, "aria-busy") == "true"
end
expect("it shows the spinner before its label") do
  js(%{(() => { const el = document.querySelector("#{loading}"); const spinner = el.querySelector('[data-slot="spinner"] svg');
        const label = el.querySelector('[data-slot="cult-ui-neumorph-button-label"]');
        return !!spinner && spinner.getBoundingClientRect().right <= label.getBoundingClientRect().left; })()})
end
expect("and dims its label to 0.7") do
  js(%{getComputedStyle(document.querySelector('#{loading} [data-slot="cult-ui-neumorph-button-label"]')).opacity}) == "0.7"
end

motion.call("reduce")
away.call
hover primary
wait 0.5
expect("under reduced motion a hovered button keeps its size") { (scale.call(primary) - 1).abs < 0.001 }
expect("while its face still lightens") { style.call(primary, "backgroundColor") == "rgb(61, 141, 245)" }
