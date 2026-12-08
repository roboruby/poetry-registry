# frozen_string_literal: true

# The stars move, as the original's do: each lives 5 to 15 seconds, then a
# new one is drawn at a new spot, in one of the two colours, and twinkles
# from the start. The proof runs with motion reduced, where the stars stay
# put, so the steps first hold that, then let the page answer that motion
# is not reduced and wait out the longest life.
stars = %(Array.from(document.querySelectorAll('[data-slot="magicui-sparkles-text"]')[0].querySelectorAll('[data-slot="magicui-sparkles-text-star"]')))
places = -> { js(%(#{stars}.map((star) => [star.style.left, star.style.top]))) }
first = places.call

expect("the first heading draws its ten stars on the server") { first.size == 10 && first.all? { |left, top| left.end_with?("%") && top.end_with?("%") } }
wait 1
expect("under reduced motion they stay where they are") { places.call == first }

js(<<~JS)
  (() => {
    const real = window.matchMedia.bind(window);
    window.matchMedia = (query) => (query.includes("reduce") ? { matches: false, media: query } : real(query));
    return true;
  })()
JS
wait 15.5
moved = places.call
note("the places after the longest life", moved.first(3))
expect("once motion is allowed, every star has moved by the end of the longest life") do
  moved.each_with_index.all? { |place, index| place != first[index] }
end
expect("each new star takes one of the two colours") do
  js(<<~JS)
    (() => {
      const root = document.querySelectorAll('[data-slot="magicui-sparkles-text"]')[0];
      const paint = (value) => { const probe = document.createElement("span"); probe.style.color = value; root.append(probe); const color = getComputedStyle(probe).color; probe.remove(); return color; };
      const value = (name) => root.getAttribute(`data-community--magicui-sparkles-text-${name}-value`);
      const allowed = [paint(value("first")), paint(value("second"))];
      return #{stars}.every((star) => allowed.includes(getComputedStyle(star).color));
    })()
  JS
end
expect("and twinkles again from the start, its new wait in place") do
  js(%(#{stars}.every((star) => star.style.animationName === "" && /^\\d+(\\.\\d+)?s$/.test(star.style.animationDelay))))
end
