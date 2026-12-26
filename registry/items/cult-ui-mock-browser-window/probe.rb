# frozen_string_literal: true

# The demo's window starts as the original's Chrome Dashboard: bare lit
# lights, the address bar, a 384 px window with its sidebar on the left.
# Safari Minimal hides the address bar and the sidebar, greys and rings
# the lights and sets the medium height, and the controls follow it;
# Chrome Dashboard, pressed from the keyboard, brings it all back. Typing
# in URL changes the address; the Show Sidebar switch hides the sidebar
# and the Sidebar Position field; Right moves the sidebar; the Browser
# and Header Style selects change the lights and the address bar; the
# Size select changes the height. Every state is waited for with a
# deadline.
window = "#browser-window"
part = ->(name) { %(#{window} [data-slot="cult-ui-mock-browser-window-#{name}"]) }
address = part.("address")
sidebar = part.("sidebar")
url = part.("url")
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

box = ->(selector) { js("(() => { const box = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [box.left, box.right, box.height]; })()") }
height = -> { box.(window)[2].round }
# The close light's fill as RGBA (a canvas reads any CSS colour), and its ring's width.
light = lambda do
  js(<<~JS)
    (() => {
      const style = getComputedStyle(document.querySelector(#{part.("close").to_json}));
      const context = document.createElement("canvas").getContext("2d");
      context.fillStyle = style.backgroundColor;
      context.fillRect(0, 0, 1, 1);
      return { fill: Array.from(context.getImageData(0, 0, 1, 1).data), ring: style.borderTopWidth };
    })()
  JS
end
red = -> { light.call["fill"].then { |(r, g, b)| r > 200 && g < 120 && b < 120 } }
grey = -> { light.call["fill"].then { |(r, g, b)| (r - g).abs < 12 && (g - b).abs < 12 } }
gap = -> { js("getComputedStyle(document.querySelector(#{part.("lights").to_json})).columnGap") }
choose = lambda do |control, word|
  click "#browser-window-#{control}"
  click %([data-slot="select-item"][data-value="#{word}"])
end

expect("the window starts at the large size, 384 px high") { settle.call { height.call == 384 } }
expect("with the address bar and its address") { visible?(address) && text(url) == "https://example.com/dashboard" }
expect("and the sidebar on the left") { visible?(sidebar) && box.(sidebar)[1] <= box.(part.("content"))[0] + 1 }
expect("chrome's lights are lit and bare, 6 px apart") { red.call && light.call["ring"] == "0px" && gap.call == "6px" }
mark = part.("close-mark")
rest = light.call["fill"]
hover part.("close")
expect("the pointer on a chrome light darkens it and shows no mark") do
  settle.call { light.call["fill"] != rest && red.call && !visible?(mark) }
end

click text: "Safari Minimal"
expect("Safari Minimal hides the address bar and the sidebar") { settle.call { !visible?(address) && !visible?(sidebar) } }
expect("and sets the medium height, 320 px") { settle.call { height.call == 320 } }
expect("its lights are grey rings, 8 px apart") { settle.call { grey.call && light.call["ring"] == "1px" && gap.call == "8px" } }
expect("the selects follow: Safari, Minimal, Medium") do
  settle.call { text("#browser-window-variant") == "Safari" && text("#browser-window-header-style") == "Minimal" && text("#browser-window-size") == "Medium" }
end
expect("the switch turns off and the Sidebar Position field goes") do
  settle.call { attr("#browser-window-show-sidebar", "aria-checked") == "false" && !visible?(text: "Sidebar Position") }
end

focus "button[value*='variant=chrome']"
press "Enter"
expect("Chrome Dashboard, from the keyboard, brings the address bar and the sidebar back") { settle.call { visible?(address) && visible?(sidebar) } }
expect("at the large height") { settle.call { height.call == 384 } }
expect("with the lit bare lights") { settle.call { red.call && light.call["ring"] == "0px" } }
expect("and the controls follow") do
  settle.call do
    text("#browser-window-variant") == "Chrome" && text("#browser-window-header-style") == "Address Bar" &&
      text("#browser-window-size") == "Large" && attr("#browser-window-show-sidebar", "aria-checked") == "true" &&
      visible?(text: "Sidebar Position")
  end
end

click "#browser-window-url"
js("document.querySelector('#browser-window-url').select()")
type "https://poetry.dev/docs"
expect("typing in URL changes the address") { settle.call { text(url) == "https://poetry.dev/docs" } }
js("document.querySelector('#browser-window-url').select()")
press "Backspace"
expect("and an empty URL empties it, as the original does") { settle.call { text(url) == "" } }

click "#browser-window-show-sidebar"
expect("Show Sidebar off hides the sidebar and the Sidebar Position field") do
  settle.call { !visible?(sidebar) && !visible?(text: "Sidebar Position") }
end
click "#browser-window-show-sidebar"
expect("and on again shows both") { settle.call { visible?(sidebar) && visible?(text: "Sidebar Position") } }

choose.("sidebar-position", "right")
expect("Sidebar Position Right moves the sidebar to the right of the main area") do
  settle.call { attr(window, "data-sidebar-position") == "right" && box.(sidebar)[0] >= box.(part.("content"))[1] - 1 }
end
expect("with its border on the left") { js("getComputedStyle(document.querySelector(#{sidebar.to_json})).borderLeftWidth") == "1px" }

radius = -> { js("getComputedStyle(document.querySelector(#{part.("address-bar").to_json})).borderTopLeftRadius") }
pill = radius.call
choose.("variant", "safari")
expect("Safari in the Browser select rings the lit lights, 8 px apart") do
  settle.call { red.call && light.call["ring"] == "1px" && gap.call == "8px" }
end
expect("and squares the address bar's corners") { settle.call { radius.call != pill } }
note "address bar corners, chrome then safari", [ pill, radius.call ]
hover part.("close")
expect("the pointer on a ringed lit light shows its dash") { settle.call { visible?(mark) } }

choose.("header-style", "minimal")
expect("Minimal in Header Style hides the address bar and greys the lights") do
  settle.call { !visible?(address) && grey.call }
end

choose.("size", "sm")
expect("Small in Size makes the window 256 px high") { settle.call { height.call == 256 } }
choose.("size", "xl")
expect("and Extra Large 512 px") { settle.call { height.call == 512 } }
