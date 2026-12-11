# frozen_string_literal: true

# The toggle row is a button named for the drawer: a click collapses it
# (aria-expanded false, the content inert, the summary's count showing),
# Enter opens it again, Space collapses it, and the ring shows on keyboard
# focus. Removing a token takes it out of the drawer.
drawer = '[data-slot="astryx-component-chat-composer-drawer"]:has([aria-label$="Attachments"])'
toggle = "#{drawer} [role=button]"
grid = "#{drawer} [data-slot=\"astryx-component-chat-composer-drawer-content-grid\"]"
summary = "#{drawer} [data-slot=\"astryx-component-chat-composer-drawer-summary\"]"
handle = "#{drawer} [data-slot=\"astryx-component-chat-composer-drawer-handle\"]"
style = ->(target, property) { js(%(getComputedStyle(document.querySelector(#{target.to_json}))[#{property.to_json}])) }

expect("the toggle starts expanded and named Collapse Attachments") do
  attr(toggle, "aria-expanded") == "true" && attr(toggle, "aria-label") == "Collapse Attachments" && attr(toggle, "tabindex") == "0"
end
expect("it controls the content") { attr(toggle, "aria-controls") == attr(grid, "id") }
expect("the handle is a 20x2 bar") do
  js(%(JSON.stringify([...Object.values(document.querySelector(#{handle.to_json}).getBoundingClientRect().toJSON()).slice(2, 4)]))) == "[20,2]"
end
expect("the drawer tucks under the composer body by the composer's corner radius") do
  radius = js(%(getComputedStyle(document.querySelector(#{drawer.to_json}).closest('[data-slot="astryx-component-chat-composer"]')).getPropertyValue("--astryx-chat-composer-radius")))
  note("the composer's radius", radius)
  tuck = js(%(parseFloat(getComputedStyle(document.querySelector(#{drawer.to_json})).marginBottom)))
  corner = js(%(parseFloat(getComputedStyle(document.querySelector(#{drawer.to_json})).borderTopLeftRadius)))
  tuck.to_f < 0 && tuck.to_f.abs == corner.to_f
end

click toggle
expect("a click collapses: aria-expanded false and the name is Expand") do
  attr(toggle, "aria-expanded") == "false" && attr(toggle, "aria-label") == "Expand Attachments"
end
expect("collapsed content is inert and the drawer is marked") do
  !attr(grid, "inert").nil? && !attr(drawer, "data-collapsed").nil?
end
expect("the summary shows the count and the label, the handle is gone") do
  style.(summary, "opacity") == "1" && style.(handle, "opacity") == "0" && text(summary).gsub(/\s+/, " ").strip == "6 Attachments"
end
expect("the content row is 0fr") { style.(grid, "gridTemplateRows").start_with?("0px") }

focus toggle
press "Enter"
expect("Enter opens it again") { attr(toggle, "aria-expanded") == "true" && attr(grid, "inert").nil? && attr(drawer, "data-collapsed").nil? }
expect("the ring shows on keyboard focus") do
  style.(toggle, "outlineStyle") == "solid" && style.(toggle, "outlineWidth") == "2px" && style.(toggle, "outlineOffset") == "3px"
end
press " "
expect("Space collapses it") { attr(toggle, "aria-expanded") == "false" && !attr(grid, "inert").nil? }
press " "
expect("Space opens it") { attr(toggle, "aria-expanded") == "true" }

before = count("#{drawer} [data-slot=\"astryx-component-token\"]")
click %(#{drawer} button[aria-label="Remove 2026-roadmap.pdf"])
expect("removing a token takes it out of the drawer") do
  count("#{drawer} [data-slot=\"astryx-component-token\"]") == before - 1 && count(%(#{drawer} button[aria-label="Remove 2026-roadmap.pdf"])) == 0
end

plain = '[data-slot="astryx-component-chat-composer-drawer"]:not(:has([role=button]))'
expect("a drawer with no count has no toggle") { count("#{plain} [data-slot=\"astryx-component-token\"]") == 2 && count("#{plain} [role=button]") == 0 }
expect("a drawer that starts collapsed shows its count and keeps its content inert") do
  start = '[data-slot="astryx-component-chat-composer-drawer"][data-collapsed]:has([aria-label="Expand User feedback requested"])'
  style.("#{start} [data-slot=\"astryx-component-chat-composer-drawer-summary\"]", "opacity") == "1" &&
    !attr("#{start} [data-slot=\"astryx-component-chat-composer-drawer-content-grid\"]", "inert").nil?
end

bg = ->(id) { js(%(getComputedStyle(document.querySelector("##{id} [data-slot=badge]")).backgroundColor)) }
expect("a hue badge in the drawer keeps its hue and a plain secondary badge keeps the neutral tint") do
  hue = bg.("chat-composer-drawer-demo-hue-badge")
  neutral = bg.("chat-composer-drawer-demo-neutral-badge")
  note("hue badge background", hue)
  note("neutral badge background", neutral)
  hue.include?("1, 113, 227") && hue != neutral && neutral != "rgba(0, 0, 0, 0)"
end
