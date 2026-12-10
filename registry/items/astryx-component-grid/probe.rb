# frozen_string_literal: true

# The grid is held by what the browser computes from its <style> block
# and classes: a count is that many tracks, a minimum width fits as many
# as the row holds and drops to one in a narrow box, a cap holds the count
# and still fills the row, the gaps are the scale's steps, the row height
# sizes the rows, and each span covers the tracks it names while the items
# keep the order they were written in.
tracks = lambda do |selector|
  js("getComputedStyle(document.querySelector(#{selector.to_json})).gridTemplateColumns").split.map(&:to_f)
end
rect = lambda do |selector|
  js("(() => { const box = document.querySelector(#{selector.to_json}).getBoundingClientRect(); " \
     "return [box.left, box.top, box.right, box.bottom]; })()")
end
style = ->(selector, property) { js("getComputedStyle(document.querySelector(#{selector.to_json})).#{property}") }
# Sets the box to a width for one reading, then lets it go.
sized = lambda do |selector, pixels, &reading|
  js("Object.assign(document.querySelector(#{selector.to_json}).style, { width: '#{pixels}px', maxWidth: 'none' })")
  answer = reading.call
  js("Object.assign(document.querySelector(#{selector.to_json}).style, { width: '', maxWidth: '' })")
  answer
end
near = ->(a, b) { (a - b).abs < 0.5 }
width = ->(box) { box[2] - box[0] }
height = ->(box) { box[3] - box[1] }

count = "#astryx-component-grid-count"
expect("columns: 3 is three equal tracks") { tracks.call(count).size == 3 && tracks.call(count).uniq.size == 1 }
expect("the count is on the root as data-columns, the gap as data-gap") { attr(count, "data-columns") == "3" && attr(count, "data-gap") == "2" }
expect("gap: 2 is twice the spacing unit between rows and columns") { style.call(count, "rowGap") == "8px" && style.call(count, "columnGap") == "8px" }
expect("a count never reflows: three tracks in 240px too") { sized.call(count, 240) { tracks.call(count).size } == 3 }
expect("the tracks' <style> block sits before the grid, scoped to it") do
  js("(() => { const grid = document.querySelector(#{count.to_json}); const sheet = grid.previousElementSibling; " \
     "return sheet.tagName === 'STYLE' && sheet.textContent.includes(grid.dataset.astryxComponentGridTracks) " \
     "&& sheet.textContent.includes('repeat(3, 1fr)'); })()")
end

spans = "#astryx-component-grid-spans"
first = "#{spans} > :nth-child(1)"
expect("the spans sit among the plain items in the order written") do
  js("[...document.querySelector(#{spans.to_json}).children].map((item) => item.dataset.slot || '').join(',')") ==
    "astryx-component-grid-span,card,astryx-component-grid-span,astryx-component-grid-span,card,astryx-component-grid-span"
end
expect("a span of three columns covers three tracks and the two gaps between") do
  track = tracks.call(spans).first
  near.call(width.call(rect.call(first)), (track * 3) + (12 * 2))
end
expect("the card inside a span fills it") { near.call(width.call(rect.call("#{first} > [data-slot=\"card\"]")), width.call(rect.call(first))) }
expect("a span of two rows is two rows tall, its card with it") do
  tall = rect.call("#astryx-component-grid-tall")
  row = height.call(rect.call("#{spans} > :nth-child(2)"))
  near.call(height.call(tall), (row * 2) + 12) && near.call(height.call(rect.call("#astryx-component-grid-tall > [data-slot=\"card\"]")), height.call(tall))
end

gallery = "#astryx-component-grid-gallery"
expect("min_width: 180 fits two tracks in 400px") { tracks.call(gallery).size == 2 }
expect("and one track, the box's whole width, in 300px") do
  sized.call(gallery, 300) { tracks.call(gallery) }.then { _1.size == 1 && near.call(_1.first, 300) }
end
expect("and in 150px one track shrinks to the box instead of overflowing it") do
  sized.call(gallery, 150) { tracks.call(gallery) }.then { _1.size == 1 && near.call(_1.first, 150) }
end

dashboard = "#astryx-component-grid-dashboard"
expect("a cap of four holds four tracks in 500px") { tracks.call(dashboard).size == 4 }
expect("in 340px two tracks of 110px or more fill the row") do
  sized.call(dashboard, 340) { tracks.call(dashboard) }.then { _1.size == 2 && _1.all? { |track| track >= 110 } && near.call(_1.sum + 16, 340) }
end
expect("the cap holds in a wide box: four tracks in 900px") { sized.call(dashboard, 900) { tracks.call(dashboard).size } == 4 }
expect("columns: :full spans every track") do
  near.call(width.call(rect.call("#{dashboard} > :last-child")), width.call(rect.call(dashboard)))
end

tiles = "#astryx-component-grid-tiles"
expect("row_height: 40 sizes the implicit rows") { style.call(tiles, "gridAutoRows") == "40px" }
expect("a tile of three rows is three rows and two gaps tall") { near.call(height.call(rect.call("#{tiles} > :nth-child(1)")), (40 * 3) + (12 * 2)) }
expect("the six tiles end on one line: 5 rows") { near.call(height.call(rect.call(tiles)), (40 * 5) + (12 * 4)) }
