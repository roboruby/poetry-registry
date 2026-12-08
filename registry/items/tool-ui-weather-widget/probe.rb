# frozen_string_literal: true

# The first card's glass strip refracts the sky through a displacement
# filter drawn for its size, red, green and blue pulled apart by
# different amounts, and the filter is redrawn when the strip resizes.
widget = '[data-controller~="community--tool-ui-weather-widget"]'
glass = "#{widget} [data-community--tool-ui-weather-widget-target~=\"glass\"]"
filter = -> { js(%(decodeURIComponent(getComputedStyle(document.querySelector(#{glass.to_json})).backdropFilter))) }
size = -> { js(%((() => { const box = document.querySelector(#{glass.to_json}).getBoundingClientRect(); return `${Math.round(box.width)}x${Math.round(box.height)}` })())) }
drawn = -> { filter.call[/<svg height="(\d+)" width="(\d+)"/] && "#{Regexp.last_match(2)}x#{Regexp.last_match(1)}" }

expect("the glass is in view") { count(glass).positive? }
expect("its backdrop runs through a displacement filter") { filter.call.include?("url(") && filter.call.include?("feDisplacementMap") }
expect("red, green and blue displaced by 87, 81 and 75") { filter.call.scan(/feDisplacementMap[^>]*scale="(\d+)"/).flatten == %w[87 81 75] }
expect("screened back together, then blurred and tinted as the original") do
  filter.call.include?('feBlend in2="displacedB" mode="screen"') && filter.call.include?("brightness(0.8) saturate(1.3)")
end
expect("the filter is drawn at the strip's size") { drawn.call == size.call }
before = size.call
js(%((() => { document.querySelector(#{widget.to_json}).style.width = "360px"; return true })()))
wait 0.5
expect("a narrower card redraws it at the new size") { size.call != before && drawn.call == size.call }
