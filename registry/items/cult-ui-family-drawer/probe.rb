# frozen_string_literal: true

# The first drawer opens from its pill on its menu, the dialog named by the
# menu's title and focus on it. Settings brings its view in with the menu hidden, focus on
# its title and the dialog named Settings; Back returns to the menu. Escape
# closes it with focus back on the pill, and after Settings was left showing
# it opens again on the menu. The confirmation flow goes from its menu
# through the warning, the typed confirmation and the last chance to
# processing, which moves on to Account Deleted by itself; a press on the
# backdrop closes it and it opens again on its menu. Close closes the
# minimal drawer. With motion on, a switch lifts the old view out of the
# flow over the new one, fades both and runs the sheet's height to the new
# view's over 0.27 s.
panel = ->(id) { %(#{id} dialog[data-slot="drawer-content"]) }
view = ->(id, name) { %(#{id} [data-cult-ui-family-drawer-view="#{name}"]) }
switch = ->(id, from, to) { %(#{view.(id, from)} [data-cult-ui-family-drawer-to="#{to}"]) }
shown = ->(id, name) { visible?(view.(id, name)) }
opened = ->(id) { js("document.querySelector('#{panel.(id)}').open") }
named = lambda do |id|
  js("(() => { const panel = document.querySelector('#{panel.(id)}'); " \
     "const title = document.getElementById(panel.getAttribute('aria-labelledby')); " \
     "return title ? title.textContent.trim() : null })()")
end
# Focus returns once the drawer has slid away; a loaded machine runs it late.
settles = lambda do |&check|
  10.times { check.call ? break : wait(0.2) }
  check.call
end

custom = "#family-drawer-custom"
click text: "Open Custom Drawer"
wait 0.6
expect("Open Custom Drawer opens the drawer on its menu") { opened.(custom) && shown.(custom, "default") && !shown.(custom, "settings") }
expect("the dialog is named by the menu's title") { named.(custom) == "Custom Menu" }
expect("and focus is on that title, not on the close button") { settles.call { active == "h2 cult-ui-family-drawer-title Custom Menu" } }
expect("the sheet floats: at most 361px wide, 16px off the bottom, 36px corners") do
  js("(() => { const box = document.querySelector('#{panel.(custom)}').getBoundingClientRect(); " \
     "return box.width <= 361 && Math.round(innerHeight - box.bottom) === 16 && " \
     "getComputedStyle(document.querySelector('#{panel.(custom)}')).borderTopLeftRadius === '36px' })()")
end
click switch.(custom, "default", "settings")
expect("Settings shows its view and hides the menu") { shown.(custom, "settings") && !shown.(custom, "default") }
expect("the dialog is named Settings now, and described by its description") do
  named.(custom) == "Settings" &&
    js("document.getElementById(document.querySelector('#{panel.(custom)}').getAttribute('aria-describedby'))?.textContent.trim()") ==
      "Configure your preferences and application settings."
end
expect("focus moved to the Settings title") { active == "h2 cult-ui-family-drawer-title Settings" }
click switch.(custom, "settings", "default")
expect("Back returns to the menu") { shown.(custom, "default") && !shown.(custom, "settings") && named.(custom) == "Custom Menu" }
click switch.(custom, "default", "settings")
press "Escape"
expect("Escape closes it") { settles.call { !opened.(custom) } }
expect("and focus is back on the pill") { settles.call { active == "button button Open Custom Drawer" } }
click text: "Open Custom Drawer"
wait 0.6
expect("it opens again on the menu, not on Settings") { opened.(custom) && shown.(custom, "default") && !shown.(custom, "settings") }
press "Escape"
settles.call { !opened.(custom) }

confirmation = "#family-drawer-confirmation"
click text: "Open Confirmation Flow"
wait 0.6
click switch.(confirmation, "default", "warning")
expect("Delete Account shows the warning") { shown.(confirmation, "warning") && named.(confirmation) == "Delete Account" }
click switch.(confirmation, "warning", "confirm")
expect("Continue shows the typed confirmation") { shown.(confirmation, "confirm") && !shown.(confirmation, "warning") && named.(confirmation) == "Confirm Deletion" }
click switch.(confirmation, "confirm", "final-warning")
click switch.(confirmation, "final-warning", "processing")
expect("Delete shows the processing view") { shown.(confirmation, "processing") && named.(confirmation) == "Processing..." }
wait 3.2
expect("which moves on to Account Deleted by itself") { settles.call { shown.(confirmation, "complete") } && !shown.(confirmation, "processing") }
@page.mouse.click(x: 8, y: 8)
expect("a press on the backdrop closes it") { settles.call { !opened.(confirmation) } }
click text: "Open Confirmation Flow"
wait 0.6
expect("and it opens again on its menu") { opened.(confirmation) && shown.(confirmation, "default") && !shown.(confirmation, "complete") }
press "Escape"
settles.call { !opened.(confirmation) }

minimal = "#family-drawer-minimal"
click text: "Open Minimal Drawer"
wait 0.6
click %(#{view.(minimal, "default")} button)
expect("Close closes the minimal drawer") { settles.call { !opened.(minimal) } }

composable = "#family-drawer-composable"
js(%(document.documentElement.dataset.motion = "full"))
click text: "Open Composable Drawer"
wait 0.8
switched = js(<<~JS)
  (() => {
    const root = document.querySelector("#{composable}")
    const leaving = root.querySelector('[data-cult-ui-family-drawer-view="default"]')
    const coming = root.querySelector('[data-cult-ui-family-drawer-view="view2"]')
    const content = root.querySelector('[data-slot="cult-ui-family-drawer-content"]')
    const before = content.getBoundingClientRect().height
    leaving.querySelector('[data-cult-ui-family-drawer-to="view2"]').click()
    const height = content.getAnimations()[0]
    const fade = leaving.getAnimations()[0]
    return { lifted: leaving.hasAttribute("data-exiting") && getComputedStyle(leaving).position === "absolute",
             both: !leaving.hidden && !coming.hidden,
             height: height ? height.effect.getTiming().duration : null,
             fade: fade ? fade.effect.getTiming().duration : null,
             before: before, after: coming.getBoundingClientRect().height }
  })()
JS
note("the switch with motion on", switched)
expect("with motion on, the old view lifts out of the flow over the new one") { switched["lifted"] && switched["both"] }
expect("the sheet's height runs over 0.27 s") { switched["height"] == 270 }
expect("and the views fade over 0.15 to 0.27 s") { switched["fade"].to_f.between?(150, 270) }
wait 0.6
expect("then the old view is hidden and back in the flow") do
  !shown.(composable, "default") && shown.(composable, "view2") &&
    !js(%(document.querySelector('#{view.(composable, "default")}').hasAttribute("data-exiting")))
end
press "Escape"
settles.call { !opened.(composable) }
js(%(delete document.documentElement.dataset.motion))
