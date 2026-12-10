# The demo's themes, in the page's order: the Warm card, the Forest card,
# the outer Warm theme and the Forest theme nested in it.
themes = '[data-slot="astryx-component-theme"]'

# A computed custom property, or a computed style, of the nth theme or of
# an element inside it.
token = ->(selector, name) { js("getComputedStyle(document.querySelector(#{selector.to_json})).getPropertyValue(#{name.to_json}).trim()") }
inside = lambda do |nth, selector, property|
  js("getComputedStyle(document.querySelectorAll(#{themes.to_json})[#{nth}].querySelector(#{selector.to_json}))[#{property.to_json}]")
end
button = lambda do |nth, label|
  js("(() => { const theme = document.querySelectorAll(#{themes.to_json})[#{nth}]; " \
     "const found = Array.from(theme.querySelectorAll('[data-slot=\"button\"]')).find((element) => element.textContent.trim() === #{label.to_json}); " \
     "return getComputedStyle(found).backgroundColor; })()")
end
primary = ->(nth) { js("getComputedStyle(document.querySelectorAll(#{themes.to_json})[#{nth}]).getPropertyValue('--primary').trim()") }

expect("four themes are on the page") { js("document.querySelectorAll(#{themes.to_json}).length") == 4 }
expect("the Warm card's --primary is Warm's accent") { primary.(0).include?("#D97706") }
expect("the Warm card's Primary button is painted in Warm's accent") { button.(0, "Primary") == "rgb(217, 119, 6)" }
expect("the Forest card's --primary is Forest's accent") { primary.(1).include?("#15803D") }
expect("the Forest card's Primary button is painted in Forest's accent") { button.(1, "Primary") == "rgb(21, 128, 61)" }
expect("the Warm card's focus ring is Warm's accent") { js("getComputedStyle(document.querySelectorAll(#{themes.to_json})[0]).getPropertyValue('--ring').trim()").include?("#D97706") }

expect("the cards take their theme's card, border and text colours") do
  inside.(0, '[data-slot="card"]', "backgroundColor") == "rgb(255, 251, 235)" &&
    inside.(0, '[data-slot="card"]', "borderTopColor") == "rgb(254, 215, 170)" &&
    inside.(0, "h3", "color") == "rgb(59, 47, 21)" &&
    inside.(0, "p", "color") == "rgb(146, 64, 14)" &&
    inside.(1, "p", "color") == "rgb(22, 101, 52)"
end
expect("each card's corner is its theme's container radius") do
  (inside.(0, '[data-slot="card"]', "borderTopLeftRadius").to_f - 20).abs < 0.1 &&
    (inside.(1, '[data-slot="card"]', "borderTopLeftRadius").to_f - 8).abs < 0.1
end

host = js("getComputedStyle(document.documentElement).getPropertyValue('--primary').trim()")
note("the host's --primary", host)
expect("outside the themes --primary is the host's") { token.("#demo", "--primary") == host && !host.include?("#D97706") }
expect("outside the themes the text is the host's") do
  js("getComputedStyle(document.querySelector('#demo')).color") == js("getComputedStyle(document.body).color")
end

expect("the nested theme overrides its parent's accent") { primary.(2).include?("#D97706") && primary.(3).include?("#15803D") }
expect("the nested theme's card is Forest's, its parent's Warm's") do
  inside.(3, '[data-slot="card"]', "backgroundColor") == "rgb(255, 255, 255)" &&
    inside.(2, '[data-slot="card"]', "backgroundColor") == "rgb(255, 251, 235)" &&
    (inside.(3, '[data-slot="card"]', "borderTopLeftRadius").to_f - 8).abs < 0.1
end

# The template's copy is never shown: it holds a value that carries a
# semicolon and a url(), and mode: :dark.
refused = js("(() => { const theme = document.querySelector('#astryx-component-theme-refused').content.querySelector(#{themes.to_json}); " \
             "return { classes: theme.className, sheet: (theme.querySelector('style') || {}).textContent || '' }; })()")
note("the refused theme's sheet", refused["sheet"])
expect("a value that carries a semicolon is refused, never written") { !refused["sheet"].include?("url(") && !refused["sheet"].include?("--border") }
expect("the values beside the refused one are still written") { refused["sheet"].include?("--primary: #0F766E;") }
expect("mode: :dark puts Poetry's dark class on the wrapper") { refused["classes"].split.include?("dark") }
