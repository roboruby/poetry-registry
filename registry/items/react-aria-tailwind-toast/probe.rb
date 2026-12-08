# frozen_string_literal: true

# Show toast stamps a toast into the toaster in the bottom right corner,
# 16px in from both edges, and its close button takes it away. The slide it
# enters and leaves on is the original's: from the right edge, fading, over
# 400ms (motion is reduced here, so the keyframes are read, not watched).
toaster = %(document.querySelector('[data-slot="toaster"].react-aria-tailwind-toast'))
stamped = %(#{toaster}.querySelector('[data-slot="toast"]'))

expect("the slide-in keyframes start a full width to the right, transparent") do
  js(<<~JS)
    (() => {
      const rules = [...document.styleSheets].flatMap((sheet) => { try { return [...sheet.cssRules] } catch { return [] } })
      const flat = rules.flatMap((rule) => rule.cssRules ? [rule, ...rule.cssRules] : [rule])
      const slide = flat.find((rule) => rule.type === CSSRule.KEYFRAMES_RULE && rule.name === "community-react-aria-tailwind-toast-slide-in")
      const from = slide && slide.findRule("0%")
      return !!from && /^100%( 0(px)?)?$/.test(from.style.translate) && from.style.opacity === "0"
    })()
  JS
end
expect("the toaster holds no toast before Show toast") { js(%(!#{stamped})) }
click text: "Show toast"
wait 0.4
expect("Show toast stamps a toast into the toaster") { js(%(!!#{stamped})) }
expect("the toast is the original's 230px card") { js(%(Math.round(#{stamped}.getBoundingClientRect().width))) == 230 }
expect("it sits 16px in from the right and bottom edges") do
  js(%((() => { const box = #{stamped}.getBoundingClientRect(); const page = document.documentElement; return Math.round(page.clientWidth - box.right) === 16 && Math.round(page.clientHeight - box.bottom) === 16 })()))
end
note "its close button's corner", js(%(getComputedStyle(#{stamped}.querySelector('[data-slot="toast-close"]')).borderTopLeftRadius))
click %([data-slot="toaster"].react-aria-tailwind-toast [data-slot="toast-close"])
wait 0.6
expect("its close button takes it away") { js(%(!#{stamped})) }
