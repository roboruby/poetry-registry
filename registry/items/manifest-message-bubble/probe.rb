# frozen_string_literal: true

# The reaction picker is a dropdown menu whose ten emoji are its items,
# laid out five to a row. The arrow keys walk them in reading order (Up
# and Down, Home and End; Left and Right move nowhere), and Enter picks
# the one in focus: its chip joins the row and the menu closes. The
# original's emoji are plain buttons in a menu that no key reaches.
picker = '[data-slot="manifest-message-bubble-reactions"] button[aria-label="Add reaction"]'
emoji = '[role="menuitem"][data-emoji]'
at = -> { js(%{Array.from(document.querySelectorAll('#{emoji}')).indexOf(document.activeElement)}) }

focus picker
press "Enter"
wait 0.3
expect("Enter on the picker opens a menu of ten emoji") { count(emoji) == 10 }
expect("with the first of them in focus") { at.call.zero? }
note("the open menu's columns", js(%{(() => {
  const tops = Array.from(document.querySelectorAll('#{emoji}')).map((item) => Math.round(item.getBoundingClientRect().top));
  return tops.filter((top) => top === tops[0]).length;
})()}))
press "ArrowDown"
expect("Down moves to the next emoji in reading order, not to the one below") { at.call == 1 }
press "ArrowRight"
expect("Right moves nowhere") { at.call == 1 }
press "ArrowLeft"
expect("nor does Left") { at.call == 1 }
press "End"
expect("End reaches the last emoji") { at.call == 9 }
press "ArrowUp"
expect("Up steps back one") { at.call == 8 }
press "Home"
expect("Home returns to the first") { at.call.zero? }
5.times { press "ArrowDown" }
expect("five steps down reach the sixth emoji, the first of the second row") { at.call == 5 }

picked = js(%{document.activeElement.dataset.emoji})
press "Enter"
wait 0.3
chip = js(%{(() => {
  const chip = Array.from(document.querySelectorAll('[data-slot="manifest-message-bubble-reactions"] > button[data-emoji]'))
    .find((button) => button.dataset.emoji === #{picked.to_json});
  const open = Array.from(document.querySelectorAll('#{emoji}')).some((item) => item.getBoundingClientRect().width > 0);
  return { shown: !chip.hidden, pressed: chip.getAttribute("aria-pressed"), count: chip.lastElementChild.textContent,
           open, focus: document.activeElement.getAttribute("aria-label") };
})()})
note("after Enter on the sixth emoji", chip)
expect("Enter picks it: its chip shows, pressed, with one reaction") { chip["shown"] && chip["pressed"] == "true" && chip["count"] == "1" }
expect("the menu closes and focus returns to the picker") { !chip["open"] && chip["focus"] == "Add reaction" }
