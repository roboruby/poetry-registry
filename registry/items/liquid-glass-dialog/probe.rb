# frozen_string_literal: true

# The dialog: a click on the trigger opens the pane as a modal dialog, focus lands in the field
# with the name selected, and the pane's glass draws in the top layer (its card is marked ready
# and its canvas holds pixels) while the pane is left out of what the glass pictures. Escape
# closes it and gives the focus back to the trigger; Cancel closes it; a press outside closes it.
# An empty name keeps it open; Enter in the field submits the form, which closes the pane and
# says Save; Command-Period cancels. The alert dialog: focus starts on its first answer, Cancel,
# a press outside does not close it, Escape does, and its main answer closes it and says so.
# Pictures of the open pane, light and dark, at the window's width.
rename = "#glass-dialog-rename"
trash = "#glass-dialog-trash"
pane = ->(id) { %{document.querySelector("#{id} dialog")} }
trigger = ->(id) { "#{id} [data-slot=\"liquid-glass-button\"]" }
answer = ->(id, nth) { %{#{pane.call(id)}.querySelectorAll("[data-liquid-glass-pick]")[#{nth}]} }

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
modal = ->(id) { js(%{#{pane.call(id)}.matches(":modal") && #{pane.call(id)}.hasAttribute("data-open")}) }
shut = ->(id) { js(%{!#{pane.call(id)}.open}) }
open_it = lambda do |id|
  click trigger.call(id)
  within.call(3) { modal.call(id) }
end
outside = lambda do
  @page.mouse.click(x: 6, y: 6)
  sleep 0.2
end
returned = ->(id) { js(%{#{pane.call(id)}.returnValue}) }
glass = ->(id) { %{#{pane.call(id)}.querySelector('[data-slot="liquid-glass-card"]')} }
# How many of the pane's canvas pixels are not transparent.
pixels = lambda do |id|
  js(<<~JS)
    (() => {
      const canvas = #{glass.call(id)}.querySelector('[data-slot="liquid-glass-liquid-glass-canvas"]');
      if (!canvas || !canvas.width) return 0;
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let shown = 0;
      for (let index = 3; index < data.length; index += 4) if (data[index] > 0) shown++;
      return shown;
    })()
  JS
end
drawn = ->(id) { js(%{#{glass.call(id)}.hasAttribute("data-liquid-glass-ready")}) && pixels.call(id) > 1000 }
width = js("innerWidth")

expect("the triggers are glass buttons, and the panes are closed") do
  count(trigger.call(rename)) == 1 && count(trigger.call(trash)) == 1 && shut.call(rename) && shut.call(trash)
end

expect("a click on the trigger opens the pane as a modal dialog") { open_it.call(rename) }
expect("focus lands in the field, with the name selected") do
  within.call(2) do
    js(<<~JS)
      (() => {
        const field = document.activeElement;
        return field?.name === "name" && field.value === "Spring launch" &&
          field.selectionStart === 0 && field.selectionEnd === field.value.length;
      })()
    JS
  end
end
expect("the pane's glass draws in the top layer: its card is marked ready and its canvas holds pixels") do
  within.call(8) { drawn.call(rename) }
end
expect("the pane is left out of the page every glass pictures") do
  js(%{#{pane.call(rename)}.hasAttribute("data-liquid-glass-skip")})
end
box = js(<<~JS)
  (() => {
    const box = #{pane.call(rename)}.getBoundingClientRect();
    const style = getComputedStyle(#{pane.call(rename)});
    return [Math.round(box.width), style.borderTopLeftRadius, style.paddingLeft, style.overflow];
  })()
JS
note("pane width, corner, padding, overflow", box)
expect("the pane is 28rem wide at most, with 38 px corners, 22 px in, and never a scroll box") do
  box[0] == [ 448, width - 32 ].min && box[1] == "38px" && box[2] == "22px" && box[3] == "visible"
end
answers = js(<<~JS)
  Array.from(#{pane.call(rename)}.querySelectorAll("[data-liquid-glass-pick]")).map((part) => {
    const box = part.getBoundingClientRect();
    return [part.innerText.trim(), Math.round(box.left), Math.round(box.top), Math.round(box.width), Math.round(box.height)];
  })
JS
note("answers", answers)
expect("the two answers are 48 px capsules of one width, side by side, the main one trailing") do
  cancel, save = answers
  cancel[0] == "Cancel" && save[0] == "Save" && cancel[4] == 48 && (cancel[3] - save[3]).abs <= 1 && cancel[2] == save[2] && save[1] > cancel[1]
end
sleep 0.4
shot("light-open-#{width}")

press "Escape"
expect("Escape closes it") { within.call(2) { shut.call(rename) } }
expect("and focus is back on the trigger") do
  js(%{document.activeElement === document.querySelector('#{trigger.call(rename)}')})
end

open_it.call(rename)
click "#{rename} [data-liquid-glass-pick]"
expect("Cancel closes it") { within.call(2) { shut.call(rename) } && returned.call(rename) == "" }

open_it.call(rename)
outside.call
expect("a press outside closes it") { within.call(2) { shut.call(rename) } }

open_it.call(rename)
press "Backspace"
click "#{rename} [data-liquid-glass-pick]", nth: 1
expect("with the name emptied, Save keeps the pane open: the form is not valid") do
  sleep 0.4
  modal.call(rename) && value("#{rename} input[name=name]") == ""
end
focus "#{rename} input[name=name]"
type "Autumn launch"
press "Enter"
expect("Enter in the field submits the form, which closes the pane and says Save") do
  within.call(2) { shut.call(rename) } && returned.call(rename) == "save"
end

open_it.call(rename)
js(%{document.activeElement.dispatchEvent(new KeyboardEvent("keydown", { key: ".", code: "Period", metaKey: true, bubbles: true, cancelable: true }))})
expect("Command-Period cancels, as Escape does") { within.call(2) { shut.call(rename) } }

expect("the alert opens on a click on its trigger") { open_it.call(trash) }
expect("its focus starts on its first answer, Cancel") do
  within.call(2) { js(%{document.activeElement === #{answer.call(trash, 0)} && document.activeElement.innerText.trim() === "Cancel"}) }
end
expect("it is an alertdialog, 20rem wide at most") do
  js(%{#{pane.call(trash)}.getAttribute("role")}) == "alertdialog" &&
    js(%{Math.round(#{pane.call(trash)}.getBoundingClientRect().width)}) == [ 320, width - 32 ].min
end
expect("the alert's glass draws too") { within.call(8) { drawn.call(trash) } }
outside.call
expect("a press outside does not close the alert") do
  sleep 0.3
  modal.call(trash)
end
press "Escape"
expect("Escape closes the alert") { within.call(2) { shut.call(trash) } }

open_it.call(trash)
click "#{trash} [data-liquid-glass-pick]", nth: 1
expect("its main answer closes it and says confirm") do
  within.call(2) { shut.call(trash) } && returned.call(trash) == "confirm"
end

js(%{void document.documentElement.classList.add("dark")})
open_it.call(trash)
expect("in the dark scheme the alert's glass turns dark-toned and draws") do
  within.call(8) { js(%{#{glass.call(trash)}.getAttribute("data-liquid-glass-tone")}) == "dark" && drawn.call(trash) }
end
sleep 0.4
shot("dark-open-#{width}")
press "Escape"
within.call(2) { shut.call(trash) }
js(%{void document.documentElement.classList.remove("dark")})
