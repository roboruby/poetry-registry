# frozen_string_literal: true

# A cell holds still between steps and each change is a 300 ms fade on the
# original's transition curve. The probe runs with reduced motion, which
# keeps the server's frame, so it reads the cell's animation from the
# item's stylesheet, plays it on the cells and seeks one cell to the middle
# of its first fade.
cell = '[data-slot="assistant-ui-elements-loading-state-cell"]'

expect("reduced motion keeps the server's frame still") { js(%(document.querySelector('#{cell}').getAnimations().length)).zero? }

animation = js(<<~JS)
  (() => {
    const find = (rules) => {
      for (const rule of rules) {
        if (rule.selectorText === '#{cell}' && rule.style.animationName) return rule.style.animation
        if (rule.cssRules) { const found = find(rule.cssRules); if (found) return found }
      }
    }
    for (const sheet of document.styleSheets) {
      try { const found = find(sheet.cssRules); if (found) return found } catch {}
    }
    return ""
  })()
JS
note "the cell's animation", animation
expect("the cell's animation eases on the original's curve") { animation.include?("cubic-bezier(0.4, 0, 0.2, 1)") }

js(%(void document.head.insertAdjacentHTML("beforeend", `<style>#{cell}[data-phase] { animation: #{animation} !important; animation-delay: 0s !important }</style>`)))
opacity_at = lambda do |ms|
  js(<<~JS)
    (() => {
      const animation = document.querySelector('#{cell}').getAnimations()[0]
      animation.pause()
      animation.currentTime = #{ms}
      return Number(getComputedStyle(document.querySelector('#{cell}')).opacity)
    })()
  JS
end
expect("a cell lights over 300 ms, eased: past halfway at 150 ms") { opacity_at.call(150).between?(0.68, 0.78) }
expect("and holds lit until 900 ms") { (opacity_at.call(600) - 0.9).abs < 0.01 && (opacity_at.call(899) - 0.9).abs < 0.01 }
expect("then dims over 300 ms, eased the same way") { opacity_at.call(1050).between?(0.27, 0.37) }
expect("and holds dim for the rest of its 2.7 s cycle") { (opacity_at.call(2000) - 0.15).abs < 0.01 }
