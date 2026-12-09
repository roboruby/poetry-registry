# frozen_string_literal: true

# Photo categories are link tags: the whole pill follows its link, with a
# pointer and no underline, and Enter on a focused tag follows it too.
# Categories shows "No categories" once its last tag is removed.
js(<<~JS)
  (() => {
    window.__followed = [];
    // A followed link is recorded, then kept from leaving the page.
    document.addEventListener("click", (event) => {
      const link = event.target.closest && event.target.closest("a[href]");
      if (!link) return;
      window.__followed.push(link.getAttribute("href"));
      event.preventDefault();
    }, true);
    return true;
  })()
JS
tag = ->(value) { %([data-slot="tag-group-tag"][data-value="#{value}"]) }
link = ->(value) { %(#{tag.(value)} [data-slot="tag-group-link"]) }
style = ->(target, property) { js(%(getComputedStyle(document.querySelector(#{target.to_json}))[#{property.to_json}])) }
paint = lambda do |token|
  js(<<~JS)
    (() => {
      const swatch = document.createElement("span");
      swatch.style.color = "var(#{token})";
      document.body.append(swatch);
      const colour = getComputedStyle(swatch).color;
      swatch.remove();
      return colour;
    })()
  JS
end
edge = lambda do |value|
  js(<<~JS)
    (() => {
      const box = document.querySelector(#{tag.(value).to_json}).getBoundingClientRect();
      const hit = document.elementFromPoint(box.left + 4, box.top + box.height / 2);
      return hit && hit.matches('[data-slot="tag-group-link"]') && hit.closest('[data-slot="tag-group-tag"]').dataset.value;
    })()
  JS
end

expect("a link tag's text is a link to its address") { attr(link.("macro"), "href") == "#macro" }
hover link.("macro")
expect("with a pointer and no underline under the pointer") do
  style.(link.("macro"), "textDecorationLine") == "none" && style.(tag.("macro"), "cursor") == "pointer"
end
expect("the pill's edge, off the text, is the link too") { edge.("portrait") == "portrait" }
click tag.("night")
expect("pressing the pill follows its link") { js("window.__followed") == [ "#night" ] }
focus tag.("landscape")
press "Enter"
expect("Enter on a focused tag follows it") { js("window.__followed") == [ "#night", "#landscape" ] }
expect("a tag that is no link keeps the default cursor") { style.(tag.("ruby"), "cursor") == "default" }

empty = '[data-slot="tag-group-empty"]'
expect("Categories shows no empty state while it holds tags") { count(empty).zero? }
%w[news travel gaming shopping].each { click %(#{tag.(_1)} [data-slot="tag-group-remove"]) }
expect("removing its last tag shows No categories") { count(empty) == 1 && text(empty) == "No categories" }
expect("in the group's 14px type and text colour") do
  style.(empty, "fontSize") == "14px" && style.(empty, "color") == paint.("--foreground")
end
