# The quotation's computed look, its cite, and its move to the right in right-to-left text.
slot = '[data-slot="astryx-component-blockquote"]'
style = lambda do |selector, props|
  js("(() => { const s = getComputedStyle(document.querySelector(#{selector.to_json})); return [#{props.map { |p| "s.#{p}" }.join(', ')}].join('|'); })()")
end

expect("six quotations are blockquotes") { js("document.querySelectorAll('blockquote#{slot}').length") == 6 }
expect("the rule is 2px solid on the inline-start edge and the padding is 16px") do
  style.("#astryx-blockquote-plain", %w[borderLeftWidth borderLeftStyle borderRightWidth paddingLeft]) == "2px|solid|0px|16px"
end
expect("it has no margin") { style.("#astryx-blockquote-plain", %w[marginTop marginRight marginBottom marginLeft]) == "0px|0px|0px|0px" }
expect("the cite is a block cite after the content, upright, 12px on 20px, 8px below") do
  style.("#astryx-blockquote-cite cite", %w[display fontStyle fontSize lineHeight marginTop]) == "block|normal|12px|20px|8px"
end
expect("the cite is a direct child, with no footer inside") do
  js("document.querySelector('#astryx-blockquote-cite').lastElementChild.tagName") == "CITE" &&
    js("document.querySelectorAll('blockquote footer').length") == 0
end
expect("a quotation with no cite has none") { js("document.querySelectorAll('#astryx-blockquote-plain cite').length") == 0 }
expect("the text is the muted colour") do
  js("getComputedStyle(document.querySelector('#astryx-blockquote-plain')).color !== getComputedStyle(document.body).color")
end
expect("in right-to-left the rule and padding are on the right") do
  style.("#astryx-blockquote-rtl", %w[borderRightWidth borderLeftWidth paddingRight paddingLeft]) == "2px|0px|16px|0px"
end
