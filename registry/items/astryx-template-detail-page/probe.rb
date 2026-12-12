# frozen_string_literal: true

# The order detail page at rest shows the order's summary and its tabs,
# Details selected, over the line items, the invoice and the timeline,
# beside the panel of notes, the customer and the fraud analysis, its
# three sections open. A tab or a row of the More menu only moves the
# selection: the content stays. The header's panel button hides the panel
# (named "Show panel" then) and shows it again ("Hide panel"), by a click
# or the keyboard; with it hidden the content spans the row. A panel
# section shuts and opens. Restock, Create label, a line item and
# Refund's confirmed action show their demo toasts, one of each kind at a
# time. On a block 1024px wide or less the panel button goes, Restock and
# Edit take a row under the summary, and the order details follow the
# main column under their heading, even when the panel was hidden.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

block = "[data-slot='astryx-template-detail-page']"
tab = ->(value) { "#detail-page-tabs [data-slot='astryx-component-tab-list-tab'][data-value='#{value}']" }
more = "#detail-page-tabs [data-astryx-component-tab-list-menu]"
toggle = "#detail-page-panel-toggle"
panel = "#detail-page-panel"
details_heading = "#detail-page-details-heading"
# The panel's sections follow its heading: Notes, Customer, Fraud Analysis.
customer_trigger = "#detail-page-panel [data-slot='collapsible']:nth-child(3) [data-slot='collapsible-trigger']"
demo_button = ->(key) { "#{block} [data-astryx-template-detail-page-toast='#{key}']:not([data-slot='alert-dialog-action'])" }
into_view = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
box = ->(selector) { js("(() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [r.left, r.top, r.right, r.bottom]; })()") }
frame_width = ->(width) { js("void (document.querySelector(#{block.to_json}).parentElement.style.width = #{width.to_json})") }

# --- at rest -------------------------------------------------------------------

expect("the order's number is the page's h1") { text("#{block} h1") == "#1001" }
expect("Details is the selected tab") { attr(tab.("details"), "aria-current") == "true" && attr(tab.("invoices"), "aria-current").nil? }
expect("the panel is a complementary landmark named Order details") do
  attr(panel, "role") == "complementary" && attr(panel, "aria-labelledby") == "detail-page-details-heading" && text(details_heading) == "Order details"
end
expect("beside the content, the panel's heading is visually hidden") { box.(details_heading)[2] - box.(details_heading)[0] <= 1 }
expect("the panel sits beside the content, 320px wide") do
  panel_box = box.(panel)
  (panel_box[2] - panel_box[0]).round == 320 && panel_box[0] >= box.("#detail-page-items-heading")[2]
end
expect("the panel button is named Hide panel") { attr(toggle, "aria-label") == "Hide panel" }
expect("the panel's three sections rest open, as h3 headings") do
  js("Array.from(document.querySelectorAll('#detail-page-panel [data-slot=\"collapsible-header\"]')).map((h) => h.tagName + ':' + h.querySelector('[data-slot=\"collapsible-trigger\"]').getAttribute('aria-expanded')).join(',')") ==
    "H3:true,H3:true,H3:true"
end
expect("the invoice totals $436.25, paid by Visa ...7482") do
  js("Array.from(document.querySelectorAll(#{"#{block} [data-slot='metadata-list'] dd".to_json})).map((dd) => dd.innerText.replace(/\\s+/g, ' ').trim()).join('|')")
    .start_with?("5 items $418.00|New customer code: NEW15 − $15.00|Free shipping (0.0lbs) USPS $0.00|Sales tax (8.25%) $33.25|$436.25|Visa ...7482 $436.25")
end

# --- the tabs ------------------------------------------------------------------

click(tab.("invoices"))
expect("a click selects Invoices") { soon.call { attr(tab.("invoices"), "aria-current") == "true" && attr(tab.("details"), "aria-current").nil? } }
expect("and the content stays") { visible?("#detail-page-items-heading") && visible?(text: "Solstice Mug") && visible?(text: "Notes") }
click(more)
expect("More opens its menu of Customer and Analysis") do
  soon.call { attr(more, "aria-expanded") == "true" && visible?("[role='menu'] [data-value='analysis']") && visible?("[role='menu'] [data-value='customer']") }
end
click("[role='menu'] [data-value='analysis']")
expect("a menu row selects it: the trigger reads Analysis and the menu shuts") do
  soon.call { attr(more, "aria-expanded") == "false" && text("#{more} [data-slot='astryx-component-tab-list-tab-label-text']") == "Analysis" }
end
expect("and the content still stays") { visible?("#detail-page-items-heading") && attr(tab.("invoices"), "aria-current").nil? }

# --- the panel -----------------------------------------------------------------

edit_right = box.(demo_button.("edit"))[2]
click(toggle)
expect("the panel button hides the panel and is named Show panel") do
  soon.call { !visible?(panel) && attr(toggle, "aria-label") == "Show panel" && attr(block, "data-panel") == "closed" }
end
expect("the content then spans the row: Create label ends under Edit") do
  soon.call { (box.(demo_button.("label"))[2] - edit_right).abs <= 1 }
end
click(toggle)
expect("a second press shows it again, named Hide panel") { soon.call { visible?(panel) && attr(toggle, "aria-label") == "Hide panel" } }
focus(toggle)
press("Enter")
expect("Enter on the button hides it too") { soon.call { !visible?(panel) && attr(toggle, "aria-label") == "Show panel" } }
press("Space")
expect("and Space shows it") { soon.call { visible?(panel) && attr(toggle, "aria-label") == "Hide panel" } }

# --- a panel section -----------------------------------------------------------

into_view.(customer_trigger)
wait(0.2)
expect("the second section is Customer") { text(customer_trigger) == "Customer" }
click(customer_trigger)
expect("a click shuts Customer, its details hidden") do
  soon.call { attr(customer_trigger, "aria-expanded") == "false" && !visible?(text: "321 Smith Road, CA 38238") }
end
click(customer_trigger)
expect("a second click opens it") { soon.call { attr(customer_trigger, "aria-expanded") == "true" && visible?(text: "321 Smith Road, CA 38238") } }

# --- the demo toasts -----------------------------------------------------------

restock = "Demo: a restock would be requested for order #1001 here"
into_view.(demo_button.("restock"))
click(demo_button.("restock"))
expect("Restock shows its demo toast") { soon.call { toasts.call.include?(restock) } }
click(demo_button.("restock"))
expect("a second Restock replaces the first") { soon.call { toasts.call.count(restock) == 1 } && stays.call { toasts.call.count(restock) == 1 } }
into_view.(demo_button.("label"))
click(demo_button.("label"))
expect("Create label shows its demo toast") { soon.call { toasts.call.include?("Demo: a shipping label would be created for order #1001 here") } }
into_view.(demo_button.("product-0"))
click(demo_button.("product-0"))
expect("a line item shows its demo toast") { soon.call { toasts.call.include?("Demo: Solstice Mug would open here") } }

refund = "#detail-page-refund > [data-slot='button']"
into_view.(refund)
click(refund)
expect("Refund asks first") { soon.call { js("document.querySelector('#detail-page-refund-content').open") && text("#detail-page-refund-title") == "Refund this order?" } }
click("#detail-page-refund [data-slot='alert-dialog-action']")
expect("its Refund closes the question and shows the demo toast") do
  soon.call { !js("document.querySelector('#detail-page-refund-content').open") && toasts.call.include?("Demo: the refund would be issued here") }
end

# --- a narrow block ------------------------------------------------------------

click(toggle)
expect("the panel is hidden before the block narrows") { soon.call { !visible?(panel) } }
frame_width.("700px")
expect("at 700px the panel button goes") { soon.call { !visible?(toggle) } }
expect("Restock and Edit take a row under the summary, half of it each") do
  soon.call do
    restock_box = box.(demo_button.("restock"))
    edit_box = box.(demo_button.("edit"))
    restock_box[1] > box.("#{block} h1")[3] && (restock_box[1] - edit_box[1]).abs < 1 && ((restock_box[2] - restock_box[0]) - (edit_box[2] - edit_box[0])).abs < 1 &&
      restock_box[2] - restock_box[0] > 300
  end
end
expect("the order details follow the main column, under their heading, though the panel was hidden") do
  soon.call do
    visible?(panel) && box.(details_heading)[2] - box.(details_heading)[0] > 100 &&
      box.(panel)[1] >= box.("#{block} .astryx-template-detail-page-content")[3] - 1
  end
end
expect("at the content's inset") do
  (js("document.querySelector(#{"#{panel} [data-slot='collapsible-trigger']".to_json}).getBoundingClientRect().left") - box.("#detail-page-items-heading")[0]).abs <= 1
end
frame_width.("")
expect("wide again, the panel is hidden as it was and the button is back") { soon.call { !visible?(panel) && visible?(toggle) && attr(toggle, "aria-label") == "Show panel" } }
click(toggle)
expect("and the button shows the panel") { soon.call { visible?(panel) } }
expect("the page stays") { js("location.pathname").end_with?("/items/astryx-template-detail-page") }
