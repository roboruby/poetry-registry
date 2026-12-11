# frozen_string_literal: true

# A link is muted and a current page semibold in the foreground colour. The
# menu crumb opens on a click and on Enter, shows its rows, and Escape closes
# it and gives focus back to the crumb.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
style = lambda do |selector, property|
  js(%(getComputedStyle(document.querySelector(#{selector.to_json})).#{property}))
end
token = lambda do |name|
  js(%((() => { const probe = document.createElement("span"); probe.style.color = "var(#{name})"; document.body.appendChild(probe);
    const value = getComputedStyle(probe).color; probe.remove(); return value; })()))
end

first = ".astryx-component-breadcrumbs nav"
link = "#{first} [data-slot='breadcrumb-link']"
page = "#{first} [data-slot='breadcrumb-page']"
expect("a link is muted, 400 weight and not underlined at rest") do
  style.(link, "color") == token.("--muted-foreground") && style.(link, "fontWeight") == "400" &&
    style.(link, "textDecorationLine") == "none"
end
expect("the current page is semibold in the foreground colour") do
  style.(page, "color") == token.("--foreground") && style.(page, "fontWeight") == "600"
end
expect("the list is 14px on a 20px line with a 4px gap") do
  style.("#{first} ol", "fontSize") == "14px" && style.("#{first} ol", "lineHeight") == "20px" &&
    style.("#{first} ol", "columnGap") == "4px"
end
expect("the default separator is drawn as a slash") do
  js(%(getComputedStyle(document.querySelector("#{first} [data-slot='breadcrumb-separator']"), "::before").content)) == '"/"'
end
expect("the supporting size is 12px on 20px and mutes the current page") do
  list = ".astryx-component-breadcrumbs-supporting nav ol"
  style.(list, "fontSize") == "12px" && style.(list, "lineHeight") == "20px" &&
    style.(".astryx-component-breadcrumbs-supporting nav [data-slot='breadcrumb-page']", "color") == token.("--muted-foreground")
end

trigger = "#astryx-component-breadcrumbs-teams [data-slot='dropdown-menu-trigger']"
expect("the menu crumb reads as crumb text, not a button") do
  style.(trigger, "color") == token.("--muted-foreground") && style.(trigger, "backgroundColor") == "rgba(0, 0, 0, 0)" &&
    style.(trigger, "paddingLeft") == "0px" && style.(trigger, "fontWeight") == "400"
end
rows = "[data-slot='dropdown-menu-content'] [role='menuitem']"
click trigger
expect("a click opens the menu with its three rows") { soon.call { count(rows) == 3 } }
press "Escape"
expect("Escape closes it") { soon.call { count(rows).zero? } }
expect("focus returns to the crumb") { soon.call { js("document.activeElement.matches(#{trigger.to_json})") } }

js(%(document.querySelector(#{trigger.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
press "Enter"
expect("Enter opens it again") { soon.call { count(rows) == 3 } }
press "Escape"
expect("Escape closes it again") { soon.call { count(rows).zero? } }
