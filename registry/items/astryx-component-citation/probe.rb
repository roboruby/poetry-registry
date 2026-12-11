# frozen_string_literal: true

# Each citation with an address is a link to it named for its source; one
# without is not focusable; hover paints the overlay.
label = ->(id) { "#astryx-component-citation-demo-#{id}" }

expect("a label with a url is a link to it that opens in a new tab") do
  attr(label.("react"), "href") == "https://react.dev" && attr(label.("react"), "target") == "_blank"
end
expect("its name includes the source's title") { attr(label.("react"), "aria-label").include?("React Documentation") }
expect("the icon label shows its title and a decorative icon") do
  text(label.("github")).include?("GitHub") && js("document.querySelector(#{label.("github").to_json} + ' [aria-hidden=\"true\"] svg') !== null")
end
expect("a label without a url is a span that cannot be focused") do
  js("document.querySelector(#{label.("internal").to_json}).tagName") == "SPAN" && attr(label.("internal"), "tabindex").nil? &&
    attr(label.("internal"), "aria-label").include?("Internal reference")
end
expect("a number with a url is a link named for its source") do
  attr(label.("number-1"), "href").nil? ? js("document.querySelector('#astryx-component-citation-demo-number-1 a').getAttribute('aria-label')").include?("TypeScript Handbook") : false
end
expect("a number without a url is a name-only group, out of the tab order") do
  js("document.querySelector('#astryx-component-citation-demo-number-3 span[data-slot=\"citation\"]').getAttribute('tabindex')").nil? &&
    js("document.querySelector('#astryx-component-citation-demo-number-3 [data-slot=\"citation\"]').getAttribute('aria-label')").include?("W3C Specification")
end
expect("Tab reaches the linked label and not the inert one") do
  js("Array.from(document.querySelectorAll('#astryx-component-citation-demo-labels [data-slot=\"astryx-component-citation\"]')).map((el) => el.matches('a'))") == [ true, true, false ]
end

hover label.("react")
overlay = lambda do
  deadline = Time.now + 3
  value = ""
  loop do
    value = js("getComputedStyle(document.querySelector(#{label.("react").to_json})).backgroundImage")
    break if value.include?("linear-gradient") || Time.now > deadline
    wait 0.1
  end
  value
end
expect("hover paints the overlay") { overlay.call.include?("linear-gradient") }
shot "hover"
