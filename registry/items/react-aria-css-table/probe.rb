# frozen_string_literal: true

# A press anywhere on a row toggles its selection, as the original's does:
# the data table's rows through select_on_row_click:, the Files table's
# through the port's controller. A selected data table row turns solid, its
# box inverted.
box = lambda do |name|
  js(<<~JS)
    (() => {
      const row = Array.from(document.querySelectorAll('[data-slot="table-body"] > [data-slot="table-row"]'))
        .find((each) => each.textContent.includes(#{name.to_json}));
      const check = row.querySelector('[role="checkbox"]');
      return { checked: check.getAttribute("aria-checked"), selected: row.hasAttribute("data-selected"),
               row: getComputedStyle(row).backgroundColor, box: getComputedStyle(check).backgroundColor };
    })()
  JS
end

expect("Charizard starts unselected") { box.call("Charizard")["checked"] == "false" }
click text: "Charizard"
wait 0.3
expect("a press on its row checks its box and selects the row") do
  state = box.call("Charizard")
  state["checked"] == "true" && state["selected"]
end
expect("the selected row's box inverts against the row") do
  state = box.call("Charizard")
  state["row"] != state["box"]
end
click text: "Charizard"
wait 0.3
expect("a second press clears it") { box.call("Charizard")["checked"] == "false" && !box.call("Charizard")["selected"] }
expect("Games starts unselected") { box.call("Games")["checked"] == "false" }
click text: "Games"
wait 0.3
expect("a press on the Games row checks its box") { box.call("Games")["checked"] == "true" }
