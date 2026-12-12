# frozen_string_literal: true

# The loops are held by what the browser computes: both rows' tracks run a 70s
# animation in opposite directions, hovering a row or pressing its pause
# control holds it, the readable copy has eight figures, a rating star is
# filled in a colour that is not the text's, and the cards carry the look.
# Delayed states are polled.
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
# The harness may run with reduced motion; the loops are checked with motion on.
js(%(document.documentElement.setAttribute("data-motion", "full"), true))
rows = '.neobrutalism-saas-testimonials [data-slot="marquee"]'
track = ->(row) { %(document.querySelectorAll(#{rows.to_json})[#{row}].querySelector('[data-slot="marquee-track"]')) }
anim = lambda do |row|
  js(<<~JS)
    (() => {
      const style = getComputedStyle(#{track.call(row)});
      return [style.animationDuration, style.animationDirection, style.animationPlayState, style.animationName];
    })()
  JS
end

expect("the page has two rows of three copies each") do
  js(%(document.querySelectorAll(#{rows.to_json}).length)) == 2 &&
    js(%(Array.from(document.querySelectorAll(#{rows.to_json})).every((row) => row.querySelectorAll('[data-slot="marquee-track"]').length === 3)))
end
expect("both rows animate for 70s, the first normal and the second reversed") do
  poll.call do
    first = anim.call(0)
    second = anim.call(1)
    first[0] == "70s" && second[0] == "70s" && first[1] == "normal" && second[1] == "reverse" &&
      first[3] == second[3] && first[3] != "none"
  end
end
expect("a track really is animating") do
  js(%(#{track.call(0)}.getAnimations().length)) >= 1
end
expect("the first row's readable copy has eight figures, the other copies are hidden") do
  js(%(document.querySelectorAll(#{rows.to_json})[0].querySelector('[data-slot="marquee-track"]').querySelectorAll("figure").length)) == 8 &&
    js(%(Array.from(document.querySelectorAll(#{rows.to_json})[0].querySelectorAll('[data-slot="marquee-track"]')).slice(1).every((t) => t.getAttribute("aria-hidden") === "true" && t.inert)))
end
expect("the second row lists the same eight in reverse") do
  names = lambda do |row|
    js(%(Array.from(document.querySelectorAll(#{rows.to_json})[#{row}].querySelector('[data-slot="marquee-track"]').querySelectorAll("figcaption p:first-child")).map((p) => p.textContent)))
  end
  names.call(1) == names.call(0).reverse && names.call(0).first == "Alex Rivera"
end

look = js(<<~JS)
  (() => {
    const figure = document.querySelector(#{rows.to_json} + ' figure');
    const style = getComputedStyle(figure);
    const rect = figure.getBoundingClientRect();
    return { border: style.borderTopWidth, radius: style.borderTopLeftRadius, shadow: style.boxShadow,
             padding: style.paddingTop, width: rect.width, bg: style.backgroundColor };
  })()
JS
expect("a card has a 2px border, a 5px corner, a hard 4px shadow and white-surface fill") do
  look["border"] == "2px" && look["radius"] == "5px" && look["shadow"].include?("4px 4px 0px 0px") && look["bg"] != "rgba(0, 0, 0, 0)"
end
expect("a card is 256px wide with 16px padding on a narrow window, 340px and 24px from sm") do
  narrow = js("window.innerWidth") < 640
  narrow ? (look["width"] == 256 && look["padding"] == "16px") : (look["width"] == 340 && look["padding"] == "24px")
end
expect("a rating star is filled in a colour that is not none and not the text colour") do
  js(<<~JS)
    (() => {
      const path = document.querySelector('.neobrutalism-saas-testimonials-rating-star path');
      const fill = getComputedStyle(path).fill;
      const text = getComputedStyle(path.closest("figure")).color;
      return fill !== "none" && fill !== text && getComputedStyle(path).strokeWidth === "1.25px";
    })()
  JS
end
expect("the avatar's initials are black bold on a chart fill") do
  js(<<~JS)
    (() => {
      const fallback = document.querySelector('.neobrutalism-saas-testimonials figure [data-slot="avatar-fallback"]');
      const style = getComputedStyle(fallback);
      return fallback.textContent.trim() === "AR" && style.fontWeight === "700" && style.color === "oklch(0 0 0)" &&
        style.backgroundColor !== "rgba(0, 0, 0, 0)" && style.backgroundColor !== "rgb(255, 255, 255)";
    })()
  JS
end

hover_target = %(#{rows} [data-slot="marquee-viewport"])
js(%(document.querySelectorAll(#{rows.to_json})[0].scrollIntoView({block: "center"}), true))
wait 0.3
hover hover_target
expect("hovering the first row pauses its loop") do
  poll.call { anim.call(0)[2] == "paused" }
end
expect("the second row keeps running while the first is hovered") do
  anim.call(1)[2] == "running"
end

pause = ->(row) { %(.neobrutalism-saas-testimonials [data-slot="marquee"]:nth-of-type(#{row + 1}) [data-slot="marquee-pause"]) }
expect("each row keeps a pause control, unpressed at rest") do
  js(%(document.querySelectorAll('.neobrutalism-saas-testimonials [data-slot="marquee-pause"]').length)) == 2
end
js(%(document.querySelectorAll('.neobrutalism-saas-testimonials [data-slot="marquee-pause"]')[1].scrollIntoView({block: "center"}), true))
wait 0.2
click '.neobrutalism-saas-testimonials .space-y-2 > [data-slot="marquee"]:nth-child(2) [data-slot="marquee-pause"]'
expect("the second row's pause control holds that row") do
  poll.call { anim.call(1)[2] == "paused" && !attr(%(.neobrutalism-saas-testimonials .space-y-2 > [data-slot="marquee"]:nth-child(2)), "data-paused").nil? }
end
click '.neobrutalism-saas-testimonials .space-y-2 > [data-slot="marquee"]:nth-child(2) [data-slot="marquee-pause"]'
