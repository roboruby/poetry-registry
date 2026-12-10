sizes = js(%[(() => [...document.querySelectorAll('#astryx-component-badge-demo-semantic [data-slot="badge"]')].map((el) => { const s = getComputedStyle(el); return [Math.round(el.getBoundingClientRect().height), parseFloat(s.borderRadius) >= 10, s.paddingLeft, s.fontSize, s.lineHeight, s.fontWeight].join("/"); }).join(","))()])
expect("every semantic badge is 20px tall, a pill, padded 8px, 12/20 medium") do
  list = sizes.to_s.split(",")
  list.size == 5 && list.all? { |row| row == "20/true/8px/12px/20px/500" }
end
expect("a long label is cut inside its container") do
  js(%[(() => { const b = document.querySelector('#astryx-component-badge-demo-truncated'); const l = b.querySelector('span'); return b.getBoundingClientRect().width <= b.parentElement.getBoundingClientRect().width + 0.5 && l.scrollWidth > l.clientWidth; })()]).to_s == "true"
end
expect("the label span has an ellipsis") do
  js(%[getComputedStyle(document.querySelector('#astryx-component-badge-demo-truncated span')).textOverflow]).to_s.include?("ellipsis")
end
expect("title: reaches the badge") do
  attr("#astryx-component-badge-demo-truncated", "title").to_s.start_with?("A label")
end
