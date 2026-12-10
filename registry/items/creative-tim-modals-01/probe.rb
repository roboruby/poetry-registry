# frozen_string_literal: true

# The demo has no server to post to: hold the submit back and count it.
js(%{(() => {
  window.resetSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.resetSubmits += 1; }, true);
})()})

trigger = "#demo [data-slot='button']"
click text: "Open Modal"
expect("the dialog opens with its title") do
  js(%{document.querySelector("#demo dialog")?.open === true}) &&
    js(%{document.querySelector("#demo dialog [data-slot='dialog-title']")?.textContent.trim()}) == "Reset Settings"
end
shot("open")
expect("the dialog holds one close button") { count("#demo dialog [data-slot='dialog-close']") == 1 }

press "Escape"
expect("Escape closes it") { js(%{document.querySelector("#demo dialog").open}) == false }
expect("and focus returns to the trigger") do
  js(%{document.activeElement?.textContent.trim()}) == "Open Modal"
end

click text: "Open Modal"
click "#reset_confirmation"
type "Reset settings"
expect("the phrase is typed") { js(%{document.querySelector("#reset_confirmation").value}) == "Reset settings" }
click text: "I understand, reset settings"
expect("the submit posts the form once") { js("window.resetSubmits") == 1 }
