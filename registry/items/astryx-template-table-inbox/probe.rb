# frozen_string_literal: true

# The inbox at rest lists nine conversations, the first open in the pane
# beside the list and painted on its cells, its last message open and
# the earlier ones shut, the unread rows marked in the table's status
# gutter. A tab filters the rows and the pane follows the queue on
# screen. A row's actions show while focus is in the row and toast;
# Delete asks first. A click or Enter on a row opens it. A message opens
# and shuts. The keyboard sizes the pane. With the pane shut the list is
# wide: the rows carry boxes after the gutter, a selection swaps the tabs
# for the bulk band, and select-all reads the tab's rows. Reply writes
# the recipients as the To field's value. Below 900px of block the list
# stands alone and an opened conversation takes the block, with a way
# back.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "[data-slot='astryx-template-table-inbox']"
data = "data-astryx-template-table-inbox"
row = ->(conversation) { "#{block} tr[#{data}-row='#{conversation}']" }
pane = ->(conversation) { "#{block} [#{data}-pane-for='#{conversation}']" }
tab = ->(value) { "#{block} [#{data}-tabs] [data-value='#{value}']" }
handle = "#{block} [role='separator']"
band = "#{block} [#{data}-band]"
toasts = "[data-slot='toast'], [data-slot='sonner-toast'], li[data-poetry-toast]"

shown = ->(selector) { js("(() => { const el = document.querySelector(#{selector.to_json}); return !!el && el.checkVisibility() })()") }
visible_rows = -> { js("Array.from(document.querySelectorAll(#{"#{block} tbody > tr[#{data}-row]".to_json})).filter((r) => !r.hidden).map((r) => r.getAttribute('#{data}-row'))") }
current = -> { js("Array.from(document.querySelectorAll(#{"#{block} tbody > tr[aria-current='true']".to_json})).map((r) => r.getAttribute('#{data}-row'))") }
open_pane = -> { js("Array.from(document.querySelectorAll(#{"#{block} [#{data}-pane-for]".to_json})).filter((p) => !p.hidden).map((p) => p.getAttribute('#{data}-pane-for'))") }
paint = ->(conversation) { js("getComputedStyle(document.querySelector(#{"#{row.(conversation)} > td:last-child".to_json})).backgroundColor") }
toast_texts = -> { js("Array.from(document.querySelectorAll('[data-astryx-template-table-inbox-toast-key]')).map((t) => t.textContent.trim())") }
scroll_to = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }
expanded = ->(conversation, index) { js("document.querySelectorAll(#{"#{pane.(conversation)} [data-slot='collapsible-trigger']".to_json})[#{index}].getAttribute('aria-expanded')") }

expect("nine conversations at rest") { visible_rows.().size == 9 }
expect("the first conversation is open beside the list") { current.() == [ "c-01" ] && open_pane.() == [ "c-01" ] && shown.(pane.("c-01")) }
expect("the open row is painted on its cells") { paint.("c-01") != "rgba(0, 0, 0, 0)" && paint.("c-02") == "rgba(0, 0, 0, 0)" }
expect("the thread's last message is open, the earlier ones shut") { [ 0, 1, 2 ].map { |i| expanded.("c-01", i) } == %w[false false true] }
expect("the tabs show the unread counts") { text(tab.("inbox")).include?("3") && text(tab.("escalations")).include?("1") }

# The table's row status: an accent dot named Unread on the unread rows,
# in a 36px gutter whose dot sits on the content line.
marks = "#{block} tbody td[data-column-key='__rowStatus'] [role='img'][aria-label='Unread']"
expect("the unread rows carry the table's status mark") { js("Array.from(document.querySelectorAll(#{marks.to_json})).map((m) => m.closest('tr').getAttribute('#{data}-row'))") == %w[c-01 c-02 c-03] }
expect("the gutter is 36px") { js("Math.round(document.querySelector(#{"#{block} thead th[data-column-key='__rowStatus']".to_json}).getBoundingClientRect().width)") == 36 }
dot_offset = -> { js("(() => { const dot = document.querySelector(#{marks.to_json}).getBoundingClientRect(); const title = document.querySelector('#table-inbox-title').getBoundingClientRect(); return Math.round(dot.left - title.left) })()") }
expect("its dot sits on the content line") { dot_offset.().abs <= 1 }
expect("and in the middle of its row") do
  js("(() => { const dot = document.querySelector(#{marks.to_json}); const d = dot.getBoundingClientRect(), r = dot.closest('tr').getBoundingClientRect(); return Math.abs(d.top + d.height / 2 - (r.top + r.height / 2)) })()") <= 0.75
end
expect("the mark is the accent colour") { js("getComputedStyle(document.querySelector(#{marks.to_json})).backgroundColor") == js("(() => { const probe = document.createElement('span'); probe.style.color = 'var(--primary)'; document.body.append(probe); const color = getComputedStyle(probe).color; probe.remove(); return color })()") }

# An attachment opens in the viewer; Escape closes it.
thumb = "#{pane.("c-01")} button[aria-label^='Open ']"
viewer = "#{pane.("c-01")} [data-slot='astryx-component-lightbox-dialog']"
scroll_to.(thumb)
click thumb
expect("an attachment opens the viewer") { soon.() { js("document.querySelector(#{viewer.to_json}).open") } }
press "Escape"
expect("Escape closes it") { soon.() { !js("document.querySelector(#{viewer.to_json}).open") } }

# A tab filters the rows; the pane follows the queue on screen.
click tab.("waiting")
expect("Waiting shows its two conversations") { soon.() { visible_rows.() == %w[c-05 c-06] } }
expect("the pane follows to the top of Waiting") { soon.() { open_pane.() == [ "c-05" ] && current.() == [ "c-05" ] } }
click tab.("escalations")
expect("Escalations shows one") { soon.() { visible_rows.() == [ "c-01" ] } }
click tab.("inbox")
expect("Inbox shows the whole queue again") { soon.() { visible_rows.().size == 9 } }

# A row's actions: hidden at rest, shown while focus is in the row.
archive = "#{row.("c-02")} button[#{data}-act='archive']"
actions = "#{row.("c-02")} .astryx-template-table-inbox-actions"
expect("a row's actions wait transparent at rest") { js("getComputedStyle(document.querySelector(#{actions.to_json})).opacity") == "0" }
scroll_to.(archive)
wait 0.2
focus archive
expect("focus in the row shows its actions") { soon.() { js("getComputedStyle(document.querySelector(#{actions.to_json})).opacity") == "1" } }
expect("the time gives up its place") { soon.() { js("document.querySelector(#{"#{row.("c-02")} .astryx-template-table-inbox-stamp".to_json}).getBoundingClientRect().width") < 1 } }
click archive
expect("Archive toasts once") { soon.() { toast_texts.().count { _1.include?("Demo: Archive would run on “SSO metadata rotation — need new certificate” here") } == 1 } }

# Delete asks first.
delete = "#{row.("c-02")} button[#{data}-act='delete']"
scroll_to.(delete)
focus delete
click delete
dialog = "#{block} [#{data}-dialog] dialog"
expect("Delete opens the confirmation named for the subject") { soon.() { js("document.querySelector(#{dialog.to_json}).open") && text("#{block} [#{data}-dialog-title]") == "Delete “SSO metadata rotation — need new certificate”?" } }
click "#{block} [#{data}-confirm]"
expect("its Delete toasts") { soon.() { toast_texts.().any? { _1.include?("would be deleted here") } } }

# A row click opens its conversation; Enter on a focused row too.
click "#{row.("c-04")} td[data-column-key='conversation']"
expect("a click opens the row's conversation") { soon.() { current.() == [ "c-04" ] && open_pane.() == [ "c-04" ] } }
expect("the opened row is painted") { paint.("c-04") != "rgba(0, 0, 0, 0)" && paint.("c-01") == "rgba(0, 0, 0, 0)" }
focus row.("c-07")
press "Enter"
expect("Enter on a row opens it") { soon.() { current.() == [ "c-07" ] } }

# A message opens and shuts.
click tab.("escalations")
expect("back on Escalations the pane shows its conversation") { soon.() { open_pane.() == [ "c-01" ] } }
first_message = "#{pane.("c-01")} [data-slot='collapsible-trigger']"
click first_message
expect("an earlier message opens") { soon.() { expanded.("c-01", 0) == "true" } }
click first_message
expect("and shuts") { soon.() { expanded.("c-01", 0) == "false" } }
click tab.("inbox")

# The keyboard sizes the pane: the handle grows the pane toward the start.
width = -> { js("document.querySelector(#{"#{block} [#{data}-pane-for]:not([hidden])".to_json}).closest('[role=complementary]').getBoundingClientRect().width").round }
before = width.()
value = attr(handle, "aria-valuenow").to_i
focus handle
press "ArrowLeft"
expect("ArrowLeft widens the pane by 10px") { soon.() { width.() == before + 10 && attr(handle, "aria-valuenow").to_i == value + 10 } }
press "ArrowRight"
expect("ArrowRight gives it back") { soon.() { width.() == before } }

# Close shuts the pane; the list is wide and its rows carry boxes.
click "#{pane.("c-07")} button[aria-label='Close conversation']"
expect("Close shuts the pane") { soon.() { open_pane.().empty? && current.().empty? && !shown.(handle) } }
expect("and hands focus to the conversation's row") { js("document.activeElement.getAttribute('#{data}-row')") == "c-07" }
box = "#{row.("c-02")} [data-astryx-component-table-select]"
expect("the wide list carries a box on every row") { soon.() { shown.(box) } }
left_of = ->(selector) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().left") }
expect("the status gutter leads the boxes") { left_of.("#{row.("c-02")} td[data-column-key='__rowStatus']") < left_of.("#{row.("c-02")} td[data-column-key='__selection']") }
click box
expect("a selection swaps the tabs for the band") { soon.() { shown.(band) && !shown.("#{block} [#{data}-tabs]") } }
expect("the band counts it") { text("#{block} [#{data}-count]") == "1 conversation selected" }
click "#{band} button[command='--clear-selection']"
expect("Unselect All brings the tabs back") { soon.() { !shown.(band) && shown.("#{block} [#{data}-tabs]") } }

# Select-all reads the tab's rows: the table hides the others. The band
# counts the selected rows on screen; the table still counts them all.
table_root = "#table-inbox-table"
select_all = "#{table_root} thead [data-astryx-component-table-select-all]"
selected_rows = -> { js("Array.from(document.querySelectorAll(#{"#{block} tbody > tr[#{data}-row][data-selected]".to_json})).map((r) => r.getAttribute('#{data}-row'))") }
band_count = -> { text("#{block} [#{data}-count]") }
click tab.("waiting")
expect("Waiting's rows, the pane still shut") { soon.() { visible_rows.() == %w[c-05 c-06] && open_pane.().empty? } }
click select_all
expect("select-all on Waiting selects its two rows alone") { soon.() { selected_rows.() == %w[c-05 c-06] && attr(select_all, "aria-checked") == "true" } }
expect("the band counts two, as the table does") { soon.() { band_count.() == "2 conversations selected" && attr(table_root, "data-selected-count") == "2" } }
click "#{row.("c-05")} td[data-column-key='subject']"
expect("an opened row stacks the list: the band goes, the tabs return") { soon.() { open_pane.() == [ "c-05" ] && !shown.(band) && shown.("#{block} [#{data}-tabs]") } }
click tab.("escalations")
expect("Escalations' row, its conversation open") { soon.() { visible_rows.() == [ "c-01" ] && open_pane.() == [ "c-01" ] } }
click "#{pane.("c-01")} button[aria-label='Close conversation']"
expect("with no selected row on screen the band stays away and select-all is clear") { soon.() { open_pane.().empty? && !shown.(band) && attr(select_all, "aria-checked") == "false" } }
expect("the table still counts the two selected rows the tab hides") { attr(table_root, "data-selected-count") == "2" }
click tab.("inbox")
expect("on Inbox the band counts them again and select-all is mixed") { soon.() { band_count.() == "2 conversations selected" && attr(select_all, "aria-checked") == "mixed" } }
click "#{band} button[command='--clear-selection']"
expect("Unselect All clears them") { soon.() { selected_rows.().empty? && attr(table_root, "data-selected-count") == "0" && shown.("#{block} [#{data}-tabs]") } }
click "#{row.("c-03")} td[data-column-key='subject']"
expect("a row opens the pane again") { soon.() { open_pane.() == [ "c-03" ] } }

# Reply opens the composer addressed from the thread, the inbox live
# behind it; closing keeps the draft, another thread starts it clean.
sheet = "#{block} [#{data}-composer] dialog"
sheet_open = -> { js("document.querySelector(#{sheet.to_json}).open") }
to_field = "#{block} [#{data}-to]"
tokens = -> { js("Array.from(document.querySelectorAll(#{"#{to_field} .astryx-component-token".to_json})).map((t) => t.textContent.trim())") }
to_value = -> { attr("#{to_field} [data-slot='astryx-component-tokenizer']", "data-community--astryx-component-tokenizer-value-value") }
expect("one To field, and no recipient field waiting in a template") do
  js("document.querySelectorAll('#table-inbox-to').length") == 1 &&
    js("Array.from(document.querySelectorAll(#{"#{block} template".to_json})).filter((t) => t.content.querySelector('[data-slot=\"astryx-component-tokenizer\"]')).length") == 0
end
subject = "#table-inbox-subject"
message = "#table-inbox-message"
reply = ->(conversation, all: false) { "#{pane.(conversation)} button[#{data}-reply='#{conversation}']#{all ? "[#{data}-all]" : ":not([#{data}-all])"}" }
scroll_to.(reply.("c-03"))
click reply.("c-03")
expect("Reply opens the composer") { soon.() { sheet_open.() } }
expect("addressed to the thread's author") { soon.() { tokens.().any? { _1.include?("Dana Osei") } } }
expect("written as the To field's value") { soon.() { to_value.() == %(["dana@osei-consulting.example"]) && tokens.().size == 1 } }
expect("its subject is the thread's, answered once") { value(subject) == "Re: Bulk export finished but the file is empty" }
expect("the inbox stays live behind it") { js("document.querySelector(#{sheet.to_json}).matches(':modal')") == false }
focus message
type "Thanks, Dana."
click "#{to_field} button[#{data}-copy='cc']"
expect("Cc joins the composer and its button goes") { soon.() { shown.("#table-inbox-cc") && !shown.("#{to_field} button[#{data}-copy='cc']") } }
click "#{block} [#{data}-composer] button[#{data}-compose='close']"
expect("Close shuts the composer") { soon.() { !sheet_open.() } }
click reply.("c-03")
expect("the same thread's draft is kept") { soon.() { sheet_open.() && value(message) == "Thanks, Dana." && shown.("#table-inbox-cc") } }
click "#{block} [#{data}-composer] button[#{data}-compose='close']"
click tab.("waiting")
expect("Waiting's first conversation opens") { soon.() { open_pane.() == [ "c-05" ] } }
scroll_to.(reply.("c-05", all: true))
click reply.("c-05", all: true)
expect("Reply all on another thread starts clean") { soon.() { sheet_open.() && value(message) == "" && !shown.("#table-inbox-cc") } }
expect("and goes to everyone outside the team") { soon.() { tokens.().size == 2 && tokens.().join(" ").include?("Hannah Lindqvist") && tokens.().join(" ").include?("Ines Duarte") } }
expect("a directory address by its id, a guest by name") { to_value.() == %(["h.lindqvist@varda.example",{"id":"i.duarte@varda.example","label":"Ines Duarte"}]) }
expect("its Cc button is back") { shown.("#{to_field} button[#{data}-copy='cc']") }
click "#{block} [#{data}-composer] button[#{data}-compose='discard']"
expect("Discard empties the draft and closes") { soon.() { !sheet_open.() && value(subject) == "" && tokens.().empty? } }
expect("the To field's value is empty") { soon.() { to_value.() == "[]" } }
