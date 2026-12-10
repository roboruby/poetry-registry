# frozen_string_literal: true

# The demo has no server to post to: hold the submit back and count it.
js(%{(() => {
  window.profileSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.profileSubmits += 1; }, true);
})()})

click text: "Open Modal"
expect("the dialog opens with its title") do
  js(%{document.querySelector("#demo dialog")?.open === true}) &&
    js(%{document.querySelector("#demo dialog [data-slot='dialog-title']")?.textContent.trim()}) == "Edit Profile"
end
shot("open")
expect("the dialog holds one close button") { count("#demo dialog [data-slot='dialog-close']") == 1 }

click text: "React"
expect("a checkbox checks") { js(%{document.querySelector("#demo dialog [data-slot='checkbox']")?.getAttribute("aria-checked")}) == "true" }
click text: "SMS"
expect("a radio checks") { js(%{document.querySelector("#demo dialog [role='radio'][data-value='sms']")?.getAttribute("aria-checked")}) == "true" }

click text: "Cancel"
expect("Cancel closes it") { js(%{document.querySelector("#demo dialog").open}) == false }
expect("and focus returns to the trigger") { js(%{document.activeElement?.textContent.trim()}) == "Open Modal" }

click text: "Open Modal"
click text: "Update Profile"
expect("the submit posts the form once") { js("window.profileSubmits") == 1 }
