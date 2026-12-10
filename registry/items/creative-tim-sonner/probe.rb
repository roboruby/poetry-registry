# frozen_string_literal: true

# Each status icon takes its own colour (success, info, warning and
# destructive are four colours, each its role's token), and a destructive
# toast's title is the popover foreground like any other toast's, in both
# schemes; a trigger stamps a toast into the toaster, restyled there too.
at_rest = ".creative-tim-sonner[role=presentation]"
toaster = '[data-slot="toaster"]'
variants = %w[success info warning destructive]
colour = ->(selector) { js(%((() => { const e = document.querySelector(#{selector.to_json}); return e && getComputedStyle(e).color })())) }
token = ->(name) { js(%((() => { const s = document.createElement("i"); s.style.color = "var(--#{name})"; document.body.append(s); const c = getComputedStyle(s).color; s.remove(); return c })())) }
icon = ->(scope, variant) { colour.(%(#{scope} [data-slot="toast"][data-variant="#{variant}"] [data-slot="toast-icon"])) }
title = ->(scope, variant) { colour.(%(#{scope} [data-slot="toast"][data-variant="#{variant}"] [data-slot="toast-title"])) }

%w[light dark].each do |scheme|
  js(%(document.documentElement.classList.toggle("dark", #{scheme == "dark"})))
  icons = variants.map { icon.(at_rest, _1) }
  note("#{scheme} icons (#{variants.join(", ")})", icons)
  expect("#{scheme}: the four status icons are four colours") { icons.compact.uniq.size == 4 }
  expect("#{scheme}: each icon is its role's colour") { variants.zip(icons).all? { |variant, painted| painted == token.(variant) } }
  expect("#{scheme}: the destructive toast's title is the success toast's colour, the popover foreground") do
    title.(at_rest, "destructive") == title.(at_rest, "success") && title.(at_rest, "destructive") == token.("popover-foreground")
  end
  expect("#{scheme}: its description stays muted") do
    colour.(%(#{at_rest} [data-slot="toast"][data-variant="destructive"] [data-slot="toast-description"])) == token.("muted-foreground")
  end
  next unless scheme == "dark"

  wait 0.5
  shot(scheme)
end
js(%(document.documentElement.classList.remove("dark")))

expect("the toaster starts empty") { count(%(#{toaster} [data-slot="toast"])) == 0 }
click text: "Show Error Toast"
wait 0.3
expect("Show Error Toast stamps an error toast into the toaster") { count(%(#{toaster} [data-slot="toast"][data-variant="destructive"])) == 1 }
expect("in the toaster its icon is red and its title is not") do
  icon.(toaster, "destructive") == token.("destructive") && title.(toaster, "destructive") == token.("popover-foreground")
end
click text: "Show Success Toast"
wait 0.3
expect("Show Success Toast stamps a second toast, its icon green") do
  count(%(#{toaster} [data-slot="toast"])) == 2 && icon.(toaster, "success") == token.("success")
end
shot("stamped")
