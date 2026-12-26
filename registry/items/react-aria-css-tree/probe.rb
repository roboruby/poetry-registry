# frozen_string_literal: true

# The Files tree takes several rows. Weekly Report and Budget start selected
# as a run and Photos alone: a selected row fills with the primary colour,
# a run squares the corners between its rows and keeps a faint hairline
# there, and each row's box stands in one column and inverts once checked.
# A press, Space and Enter select and let go, Shift with a press or an
# arrow takes a run, the chevron opens without selecting, and the look
# follows every change. The Folders tree does not select: it holds no box,
# a press opens a row, and the hairline stops at the last row showing. The
# Library tree holds its rows in two groups, Photos and Documents, the
# original's sections, and selects as the Files tree does: each group
# stands under its heading, 16px under the group before it, the tree is
# still one Tab stop and its arrows cross from group to group, the
# hairline stops at the last row showing in each group, and a run of
# selected rows keeps its round corners at a group's edge. The fourth
# tree is one a person rearranges, the original's drag and drop example:
# every row starts with a grip, the grips and the boxes each in one column,
# and its four move buttons show at the row's end only under the pointer
# or the keyboard. A drag with the real mouse draws the original's line
# between two rows, at the depth the pointer's sideways travel chooses
# where a folder ends, or marks the row the held one would go under; the
# buttons, Alt with an arrow, and a drop each move a row through the pilot
# host and leave the folders a person closed, the selection and the other
# trees as they were. A move that cannot be made, asked by a form written
# by hand, is answered with the tree as it was. The busy and the refused
# looks are set by hand, since the pilot host answers every move.
files = %([data-slot="tree"][aria-label="Files"])
folders = %([data-slot="tree"][aria-label="Folders"])
library = %([data-slot="tree"][aria-label="Library"])
groups = %(#{library} [data-slot="tree-group"])
headings = %(#{library} [data-slot="tree-group-heading"])
row = ->(value, tree = files) { %(#{tree} [data-slot="tree-item"][data-value="#{value}"]) }
label = ->(value, tree = files) { %(#{row.(value, tree)} [data-slot="tree-item-label"]) }
box = ->(value, tree = files) { %(#{row.(value, tree)} [data-slot="tree-item-checkbox"]) }
toggle = ->(value, tree = files) { %(#{row.(value, tree)} [data-slot="tree-item-toggle"]) }
paint = lambda do |colour|
  js(<<~JS)
    (() => {
      const swatch = document.createElement("span");
      swatch.style.backgroundColor = #{colour.to_json};
      document.body.append(swatch);
      const painted = getComputedStyle(swatch).backgroundColor;
      swatch.remove();
      return painted;
    })()
  JS
end
look = lambda do |value, tree = files|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{row.(value, tree).to_json});
      const style = getComputedStyle(element);
      const line = getComputedStyle(element, "::after");
      return {
        fill: style.backgroundColor, text: style.color,
        top: [style.borderTopLeftRadius, style.borderTopRightRadius],
        bottom: [style.borderBottomLeftRadius, style.borderBottomRightRadius],
        line: line.content === "none" ? null : line.borderBottomColor,
        outline: [style.outlineColor, style.outlineOffset]
      };
    })()
  JS
end
box_look = lambda do |value|
  js(%((() => { const style = getComputedStyle(document.querySelector(#{box.(value).to_json})); return [style.width, style.height, style.backgroundColor, style.color]; })()))
end
left = ->(selector) { js(%(Array.from(document.querySelectorAll(#{selector.to_json})).map((element) => Math.round(element.getBoundingClientRect().left)))) }
line = ->(value, tree) { js(%(getComputedStyle(document.querySelector(#{row.(value, tree).to_json}), "::after").content !== "none")) }
turn = ->(value, tree) { js(%(getComputedStyle(document.querySelector(#{"#{toggle.(value, tree)} svg".to_json})).rotate)) }
selected = ->(value, tree = files) { attr(row.(value, tree), "aria-selected") == "true" && attr(box.(value, tree), "aria-checked") == "true" }
focused = -> { js("document.activeElement.dataset.value") }
# The top and bottom edges of the nth element a selector finds.
spot = lambda do |selector, nth = 0|
  js(%((() => { const box = document.querySelectorAll(#{selector.to_json})[#{nth}].getBoundingClientRect(); return [box.top, box.bottom].map((edge) => Math.round(edge * 100) / 100); })()))
end
in_library = -> { js(%(document.activeElement.closest(#{library.to_json}) !== null)) }
chosen = -> { js(%(Array.from(document.querySelectorAll(#{%(#{library} [data-slot="tree-item"][aria-selected="true"]).to_json})).map((element) => element.dataset.value))) }
opened = -> { js(%(Array.from(document.querySelectorAll(#{%(#{library} [data-slot="tree-item"][aria-expanded="true"]).to_json})).map((element) => element.dataset.value))) }

primary = paint.("var(--primary)")
on_primary = paint.("var(--primary-foreground)")
faint = paint.("color-mix(in oklab, var(--primary-foreground) 30%, transparent)")
clear = "rgba(0, 0, 0, 0)"
square = %w[0px 0px]
rounded = look.("documents")["top"]

# At rest: the run, the row alone, the boxes.
expect("Weekly Report, Budget and Photos start selected, and no other row") do
  %w[weekly-report budget photos].all? { selected.(_1) } && %w[documents project archive notes].none? { selected.(_1) }
end
expect("a row's corners are round") { rounded.none?("0px") }
expect("a selected row fills with the primary colour and its text takes the primary foreground") do
  look.("budget").values_at("fill", "text") == [ primary, on_primary ] && primary != on_primary
end
expect("a row that is not selected has no fill") { look.("documents")["fill"] == clear }
expect("Weekly Report, over Budget, squares its bottom corners and keeps its top ones") do
  look.("weekly-report").values_at("top", "bottom") == [ rounded, square ]
end
expect("Budget squares its top corners and keeps its bottom ones") { look.("budget").values_at("top", "bottom") == [ square, rounded ] }
expect("the hairline between the two is faint, and the one under Budget is gone") do
  look.("weekly-report")["line"] == faint && look.("budget")["line"] == clear
end
expect("Photos, selected alone, keeps all four corners") { look.("photos").values_at("fill", "top", "bottom") == [ primary, rounded, rounded ] }
expect("a checked box is 18px, in the primary foreground, its check in the primary colour") do
  box_look.("budget") == [ "18px", "18px", on_primary, primary ]
end
expect("a box that is not checked is an 18px outline") { box_look.("documents").first(3) == [ "18px", "18px", clear ] }
expect("the eight boxes stand in one column") do
  edges = left.(%(#{files} [data-slot="tree-item"]:not([hidden]) [data-slot="tree-item-checkbox"]))
  edges.size == 8 && edges.uniq.size == 1
end
expect("and the labels indent 16px a level after them") do
  left.(label.("weekly-report")).first - left.(label.("documents")).first == 32
end

# A press selects and lets go; a disabled row stays out.
click label.("notes")
expect("a press on Notes.txt selects it, filled under the pointer") { selected.("notes") && look.("notes")["fill"] == primary }
expect("alone, it keeps all four corners") { look.("notes").values_at("top", "bottom") == [ rounded, rounded ] }
click label.("notes")
expect("a second press lets it go") { !selected.("notes") && look.("notes")["fill"] == clear }
click label.("shared")
expect("a press on the disabled row selects nothing") do
  attr(row.("shared"), "aria-selected").nil? && attr(box.("shared"), "aria-checked") == "false" && look.("shared")["fill"] == clear
end

# Shift with a press takes the run from the row last pressed.
click label.("documents")
expect("a press on Documents selects it, alone above Project") { selected.("documents") && look.("documents")["bottom"] == rounded }
@page.keyboard.hold(:shift) { click label.("project") }
expect("Shift with a press on Project selects the run from Documents") { selected.("documents") && selected.("project") }
expect("Documents squares its bottom corners") { look.("documents").values_at("top", "bottom") == [ rounded, square ] }
expect("Project, between Documents and Weekly Report, squares all four") do
  look.("project").values_at("fill", "top", "bottom") == [ primary, square, square ]
end

# The keyboard: arrows move, Space and Enter select and let go.
3.times { press "ArrowDown" }
expect("the arrows move focus to Archive and select nothing") { focused.() == "archive" && !selected.("archive") }
press "Space"
expect("Space selects Archive") { selected.("archive") && look.("archive")["fill"] == primary }
expect("Archive joins Budget above it and Photos below it, across the row it hides") do
  look.("archive").values_at("top", "bottom") == [ square, square ] && look.("budget")["bottom"] == square &&
    look.("photos").values_at("top", "bottom") == [ square, rounded ]
end
expect("its focus outline is in the primary foreground, 4px in") { look.("archive")["outline"] == [ on_primary, "-4px" ] }
press "Enter"
expect("Enter lets Archive go") { !selected.("archive") && look.("archive")["fill"] == clear }
expect("the run parts: Budget and Photos round their corners again") do
  look.("budget")["bottom"] == rounded && look.("photos")["top"] == rounded
end
expect("and the outline is the ring's again, 2px in") { look.("archive")["outline"] == [ paint.("var(--ring)"), "-2px" ] }

# Shift with an arrow takes a run and gives it back.
@page.keyboard.hold(:shift) { @page.keyboard.type(:down) }
wait 0.2
expect("Shift with ArrowDown selects Archive and Photos as a run") do
  selected.("archive") && selected.("photos") && look.("archive")["bottom"] == square && look.("photos")["top"] == square
end
@page.keyboard.hold(:shift) { @page.keyboard.type(:up) }
wait 0.2
expect("Shift with ArrowUp gives Photos back") do
  selected.("archive") && !selected.("photos") && look.("photos")["fill"] == clear && look.("archive")["bottom"] == rounded
end

# The chevron opens and closes, and selects nothing.
click toggle.("photos")
expect("the chevron opens Photos without selecting it") do
  attr(row.("photos"), "aria-expanded") == "true" && !selected.("photos") && visible?(row.("image-1"))
end
expect("and turns 90 degrees") { turn.("photos", files) == "90deg" }

# The tree that does not select.
expect("the Folders tree holds no box") { count(%(#{folders} [data-slot="tree-item-checkbox"])) == 0 }
expect("its last row showing, Photos, has no hairline though hidden rows follow it") do
  !line.("photos", folders) && line.("project", folders)
end
click label.("photos", folders)
expect("a press opens Photos there and selects nothing") do
  attr(row.("photos", folders), "aria-expanded") == "true" && attr(row.("photos", folders), "aria-selected").nil?
end
expect("its chevron turns 90 degrees") { turn.("photos", folders) == "90deg" }
expect("and the hairline moves down to the row before the new last one") do
  line.("photos", folders) && line.("image-1", folders) && !line.("image-2", folders)
end

# The tree in sections: two groups under their headings, at rest.
expect("the Library tree holds two groups, each named by its heading") do
  js(%(Array.from(document.querySelectorAll(#{groups.to_json})).map((group) => document.getElementById(group.getAttribute("aria-labelledby")).textContent.trim()))) == %w[Photos Documents]
end
heading_looks = js(<<~JS)
  Array.from(document.querySelectorAll(#{headings.to_json})).map((element) => {
    const style = getComputedStyle(element);
    return {
      size: style.fontSize, weight: style.fontWeight, colour: style.color,
      padding: [style.paddingTop, style.paddingRight, style.paddingBottom, style.paddingLeft],
      height: element.getBoundingClientRect().height, stop: element.getAttribute("tabindex")
    };
  })
JS
expect("a heading is 16px and medium, in the text colour, padded 4px by 8px, 26px tall") do
  heading_looks.size == 2 && heading_looks.all? do |heading|
    heading.values_at("size", "weight", "colour", "padding", "height") == [ "16px", "500", paint.("var(--foreground)"), %w[4px 8px 4px 8px], 26 ]
  end
end
expect("its words start where the rows' boxes do") do
  left.(%(#{headings} [role="rowheader"])).uniq == left.(box.("my-photos", library))
end
expect("a group's rows stand flush under its heading") do
  spot.(headings)[1] == spot.(row.("my-photos", library))[0] && spot.(row.("my-photos", library))[1] == spot.(row.("shared-photos", library))[0]
end
expect("the Documents group stands 16px under the Photos group") { (spot.(groups, 1)[0] - spot.(groups, 0)[1]).round(2) == 16 }
expect("and only it takes that space: the first group has none above it, and neither has any under it") do
  js(%(Array.from(document.querySelectorAll(#{groups.to_json})).map((group) => [getComputedStyle(group).marginTop, getComputedStyle(group).marginBottom]))) == [ %w[0px 0px], %w[16px 0px] ]
end
expect("the last row showing in each group has no hairline, though hidden rows and another group follow it") do
  line.("my-photos", library) && !line.("shared-photos", library) && line.("my-documents", library) && !line.("shared-documents", library)
end
expect("Shared Photos and My Documents start selected, one on each side of the Documents heading") do
  chosen.() == %w[shared-photos my-documents] && selected.("shared-photos", library) && selected.("my-documents", library)
end
expect("no run joins across a group's edge: each keeps all four corners") do
  %w[shared-photos my-documents].all? { look.(_1, library).values_at("fill", "top", "bottom") == [ primary, rounded, rounded ] }
end

# The keyboard: one Tab stop for the whole tree, and arrows that cross the headings.
expect("the whole tree holds one Tab stop, its first row, and no heading is one") do
  js(%(Array.from(document.querySelectorAll(#{%(#{library} [tabindex="0"]).to_json})).map((element) => element.dataset.value))) == %w[my-photos] &&
    heading_looks.all? { _1["stop"].nil? }
end
focus row.("photos", folders)
press "Tab"
expect("Tab from the Folders tree lands on My Photos") { in_library.() && focused.() == "my-photos" }
press "ArrowDown"
expect("ArrowDown moves to Shared Photos, the last row showing in Photos") { focused.() == "shared-photos" }
press "ArrowDown"
expect("ArrowDown again crosses the Documents heading to My Documents") { focused.() == "my-documents" }
press "ArrowUp"
expect("and ArrowUp crosses back to Shared Photos") { focused.() == "shared-photos" }
press "End"
expect("End goes to the last row of the last group") { focused.() == "shared-documents" }
press "Home"
expect("and Home to the first row of the first") { focused.() == "my-photos" }
expect("the keys selected nothing") { chosen.() == %w[shared-photos my-documents] }
press "Tab"
expect("a second Tab leaves the tree: no other row and no heading stops it") { !in_library.() }

# Selection inside groups: a run joins within a group and ends at its edge.
click label.("my-photos", library)
expect("a press on My Photos selects it and joins it to Shared Photos under it") do
  selected.("my-photos", library) && look.("my-photos", library).values_at("top", "bottom") == [ rounded, square ]
end
expect("the run ends at the group's edge: Shared Photos squares its top corners only, and My Documents none") do
  look.("shared-photos", library).values_at("top", "bottom") == [ square, rounded ] &&
    look.("my-documents", library).values_at("top", "bottom") == [ rounded, rounded ]
end
@page.keyboard.hold(:shift) { click label.("shared-documents", library) }
expect("Shift with a press on Shared Documents selects the run across the heading, all four rows") do
  chosen.() == %w[my-photos shared-photos my-documents shared-documents]
end
expect("and the run still parts at the heading: two joined pairs, round at the group's edge") do
  look.("shared-photos", library).values_at("top", "bottom") == [ square, rounded ] &&
    look.("my-documents", library).values_at("top", "bottom") == [ rounded, square ] &&
    look.("shared-documents", library).values_at("top", "bottom") == [ square, rounded ]
end

# A row opened inside a group, and a press on a heading.
click toggle.("shared-photos", library)
expect("the chevron opens Shared Photos inside its group") do
  opened.() == %w[shared-photos] && visible?(row.("shared-photo-1", library))
end
expect("its rows indent 16px under it") do
  left.(label.("shared-photo-1", library)).first - left.(label.("shared-photos", library)).first == 16
end
expect("and the hairline moves down to the row before the group's new last one") do
  line.("shared-photos", library) && line.("shared-photo-1", library) && !line.("shared-photo-2", library)
end
click headings
expect("a press on a heading selects and opens nothing") do
  chosen.() == %w[my-photos shared-photos my-documents shared-documents] && opened.() == %w[shared-photos]
end

# Rows outside any group, which the demo does not hold: a bare row is stood
# before the first group, read and taken out, then another after the last
# group. Each stands alone, so only groups follow the first.
strays = js(<<~JS)
  (() => {
    const tree = document.querySelector(#{library.to_json});
    const sets = tree.querySelectorAll('[data-slot="tree-group"]');
    const stray = () => {
      const row = document.createElement("div");
      row.setAttribute("data-slot", "tree-item");
      row.setAttribute("role", "row");
      row.textContent = "Stray";
      return row;
    };
    const lined = (row) => getComputedStyle(row, "::after").content !== "none";
    const before = stray();
    tree.insertBefore(before, sets[0]);
    const read = { before: lined(before), above: getComputedStyle(sets[0]).marginTop };
    before.remove();
    const after = stray();
    tree.append(after);
    read.after = lined(after);
    read.under = Math.round((after.getBoundingClientRect().top - sets[1].getBoundingClientRect().bottom) * 100) / 100;
    after.remove();
    return read;
  })()
JS
expect("a row written before a group keeps its hairline, and the group stands 16px under it") do
  strays.values_at("before", "above") == [ true, "16px" ]
end
expect("a row written after the last group sits directly under it, with no hairline of its own") do
  strays.values_at("after", "under") == [ false, 0 ]
end

# The tree a person rearranges, the original's drag and drop example. Every
# move is a PATCH the pilot host answers with the demo rendered again and
# morphed in, so each expectation waits for that answer.
arranged = %([data-slot="tree"][aria-label="Files to arrange"])
glyph = ->(value) { %(#{row.(value, arranged)} [data-slot="tree-item-grip"] svg) }
moves = ->(value) { %(#{row.(value, arranged)} [data-slot="tree-item-moves"]) }
move = ->(value, name) { %(#{row.(value, arranged)} [data-move="#{name}"]) }
status = %(#{arranged} [data-slot="tree-status"])
# The tree as it shows, top to bottom: each row's depth and value, and a row a closed folder hides in brackets.
shape = lambda do
  js(%(Array.from(document.querySelectorAll(#{%(#{arranged} [data-slot="tree-item"]).to_json})).map((each) => each.hidden ? "(" + each.dataset.value + ")" : each.dataset.level + " " + each.dataset.value)))
end
# Waits for the host's answer: the rows as wanted, and the tree no longer busy. A loaded machine takes seconds.
answered = lambda do |wanted|
  300.times do
    break if shape.() == wanted && attr(arranged, "data-busy").nil?

    sleep 0.1
  end
  sleep 0.2
  shape.() == wanted && attr(arranged, "data-busy").nil?
end
place = lambda do |selector|
  js(%((() => { const box = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [box.left, box.top, box.width, box.height]; })()))
end
centre = lambda do |selector|
  left, top, width, height = place.(selector)
  [ left + width / 2, top + height / 2 ]
end
# How far in from its row's start each element a selector finds begins.
inset = lambda do |selector|
  js(%(Array.from(document.querySelectorAll(#{selector.to_json})).map((element) => Math.round((element.getBoundingClientRect().left - element.closest('[data-slot="tree-item"]').getBoundingClientRect().left) * 100) / 100)))
end
style = ->(selector, property) { js(%(getComputedStyle(document.querySelector(#{selector.to_json}))[#{property.to_json}])) }
shown = ->(value) { [ style.(moves.(value), "position"), style.(moves.(value), "opacity"), style.(moves.(value), "pointerEvents") ] }
# The real mouse takes a row up by its grip, and carries it.
take = lambda do |value|
  x, y = centre.(glyph.(value))
  @page.mouse.move(x: x, y: y)
  sleep 0.15
  @page.mouse.down
  sleep 0.15
  x
end
carry = lambda do |x, y|
  @page.mouse.move(x: x, y: y, steps: 6)
  sleep 0.25
end
let_go = lambda do
  @page.mouse.up
  sleep 0.1
end
# What a drag draws: the held row, the row the drop is drawn at, the line or the mark on it.
drawn = lambda do
  js(<<~JS)
    (() => {
      const tree = document.querySelector(#{arranged.to_json});
      const held = tree.querySelector('[data-slot="tree-item"][data-dragging]');
      const marked = tree.querySelector("[data-drop-position]");
      const line = marked && getComputedStyle(marked, "::before");
      const style = marked && getComputedStyle(marked);
      return {
        dragging: tree.hasAttribute("data-dragging"),
        held: held && [held.dataset.value, getComputedStyle(held).opacity, getComputedStyle(held).backgroundColor],
        at: marked && [marked.dataset.value, marked.dataset.dropPosition],
        level: tree.style.getPropertyValue("--poetry-tree-drop-level"),
        line: line && line.display !== "none" ? [line.left, line.right, line.height, line.backgroundColor, line.zIndex] : null,
        edge: line && [line.top, line.bottom],
        outline: style && [style.outlineStyle, style.outlineWidth, style.outlineColor, style.outlineOffset],
        fill: style && style.backgroundColor, text: style && style.color
      };
    })()
  JS
end
elsewhere = lambda do
  js(<<~JS)
    (() => {
      const values = (selector) => Array.from(document.querySelectorAll(selector)).map((element) => element.dataset.value);
      return [
        values(#{%(#{files} [data-slot="tree-item"][aria-selected="true"]).to_json}), values(#{%(#{files} [data-slot="tree-item"][aria-expanded="true"]).to_json}),
        values(#{%(#{folders} [data-slot="tree-item"][aria-expanded="true"]).to_json}),
        values(#{%(#{library} [data-slot="tree-item"][aria-selected="true"]).to_json}), values(#{%(#{library} [data-slot="tree-item"][aria-expanded="true"]).to_json})
      ];
    })()
  JS
end
tint = paint.("color-mix(in oklab, var(--primary) 15%, transparent)")
text_colour = paint.("var(--foreground)")
start = [ "1 documents", "2 project", "3 report", "3 budget", "1 photos", "2 image1", "2 image2" ]
others = elsewhere.()
js(%(void document.querySelector(#{arranged.to_json}).scrollIntoView({ block: "center" })))
@page.mouse.move(x: 5, y: 5)
wait 0.2

# At rest: the grip, the columns, the moves out of the way, the status row.
expect("the tree a person rearranges starts as the original's, every folder open") { shape.() == start }
expect("every row starts with its grip, the original's 16px glyph, 4px in and in one column whatever the row's depth") do
  inset.(%(#{arranged} [data-slot="tree-item-grip"] svg)) == [ 4 ] * 7 &&
    start.all? { |entry| place.(glyph.(entry.split.last)).last(2) == [ 16, 16 ] }
end
expect("the glyph stands in the middle of its 32px row") do
  (place.(glyph.("budget"))[1] - place.(row.("budget", arranged))[1]).round(2) == 8 && place.(row.("budget", arranged))[3] == 32
end
expect("it is in the row's text colour, shows a grab cursor, and is hidden from assistive technology") do
  style.(glyph.("budget"), "color") == text_colour && style.(glyph.("budget"), "cursor") == "grab" &&
    attr(%(#{row.("budget", arranged)} [data-slot="tree-item-grip"]), "aria-hidden") == "true"
end
expect("the boxes stand in one column after the grips, 28px in") { inset.(%(#{arranged} [data-slot="tree-item-checkbox"])) == [ 28 ] * 7 }
expect("and a label starts 78px in, 16px more a level") do
  inset.(%(#{arranged} [data-slot="tree-item-label"])) == [ 78, 94, 110, 110, 78, 94, 94 ]
end
expect("the hairline starts 58px in under a folder and under a file where its label starts") do
  %w[documents project report image1].map { |value| js(%(getComputedStyle(document.querySelector(#{row.(value, arranged).to_json}), "::after").left)) } == %w[58px 74px 110px 94px]
end
expect("a row's four move buttons are out of its line at rest, there for assistive technology by their names") do
  shown.("budget") == %w[absolute 0 none] &&
    js(%(Array.from(document.querySelectorAll(#{%(#{moves.("budget")} [data-move]).to_json})).map((button) => button.getAttribute("aria-label")))) ==
      [ "Move Budget up", "Move Budget down", "Move Budget out a level", "Move Budget in a level" ]
end
expect("so the longest label, Weekly Report two levels in, is not cut") do
  js(%((() => { const words = document.querySelector(#{label.("report", arranged).to_json}); return words.scrollWidth <= words.clientWidth; })()))
end
expect("the status row closes the tree and shows nothing") do
  js(%(document.querySelector(#{arranged.to_json}).lastElementChild === document.querySelector(#{status.to_json}))) && style.(status, "display") == "none"
end
expect("the last row showing has no hairline, the status row after it or not") { !line.("image2", arranged) && line.("image1", arranged) }

# The pointer over a row shows its moves; the keyboard on a row shows them too.
hover label.("budget", arranged)
expect("the pointer over Budget stands its four buttons at the row's end, bare glyph buttons 16px wide, as the grip and the chevron are, in the text colour") do
  buttons = js(<<~JS)
    Array.from(document.querySelectorAll(#{%(#{moves.("budget")} [data-move]).to_json})).map((button) => {
      const style = getComputedStyle(button);
      return [button.offsetWidth, button.offsetHeight, style.color, style.borderTopWidth, style.boxShadow, button.disabled];
    })
  JS
  ends = place.(moves.("budget"))
  row_box = place.(row.("budget", arranged))
  shown.("budget") == %w[static 1 auto] && (row_box[0] + row_box[2] - ends[0] - ends[2]).round(2) == 4 &&
    buttons.map { _1.first(5) }.uniq == [ [ 16, 24, text_colour, "0px", "none" ] ] && buttons.map(&:last) == [ false, true, false, false ]
end
expect("no other row shows its own") { shown.("report") == %w[absolute 0 none] }
hover move.("budget", "up")
wait 0.3
expect("a button under the pointer tints, and the row does not") do
  style.(move.("budget", "up"), "backgroundColor") == paint.("color-mix(in oklab, var(--foreground) 7%, transparent)") &&
    look.("budget", arranged)["fill"] == clear
end
@page.mouse.move(x: 5, y: 5)
wait 0.2
expect("the pointer gone, they are out of the line again") { shown.("budget") == %w[absolute 0 none] }

# The buttons, through the host and back.
hover label.("budget", arranged)
click move.("budget", "up")
expect("Up on Budget moves it before Weekly Report, once the host has answered") do
  answered.([ "1 documents", "2 project", "3 budget", "3 report", "1 photos", "2 image1", "2 image2" ])
end
expect("the row keeps focus through its move") { focused.() == "budget" }
click move.("budget", "down")
expect("Down moves it back") { answered.(start) }
click move.("budget", "indent")
expect("Indent puts Budget under Weekly Report, the sibling above it, which becomes a folder and shows it") do
  answered.([ "1 documents", "2 project", "3 report", "4 budget", "1 photos", "2 image1", "2 image2" ]) &&
    attr(row.("report", arranged), "aria-expanded") == "true"
end
expect("its label indents a level more, and its grip and its box stay in their columns") do
  inset.(label.("budget", arranged)) == [ 126 ] && inset.(glyph.("budget")) == [ 4 ] && inset.(box.("budget", arranged)) == [ 28 ]
end
click move.("budget", "outdent")
expect("Outdent brings it back after Weekly Report, a file again") do
  answered.(start) && attr(row.("report", arranged), "aria-expanded").nil?
end

# The keys: Alt with Up or Down, Alt and Shift with Right or Left.
@page.mouse.move(x: 5, y: 5)
focus row.("project", arranged)
press "ArrowDown"
expect("the arrows move focus to Weekly Report, and the keyboard on a row shows its moves") do
  focused.() == "report" && shown.("report") == %w[static 1 auto] && shown.("budget") == %w[absolute 0 none]
end
@page.keyboard.hold(:alt) { @page.keyboard.type(:down) }
expect("Alt with ArrowDown moves Weekly Report after Budget") do
  answered.([ "1 documents", "2 project", "3 budget", "3 report", "1 photos", "2 image1", "2 image2" ]) && focused.() == "report"
end
@page.keyboard.hold(:alt) { @page.keyboard.type(:up) }
expect("Alt with ArrowUp moves it back") { answered.(start) && focused.() == "report" }
focus row.("photos", arranged)
@page.keyboard.hold(:alt, :shift) { @page.keyboard.type(:right) }
expect("Alt and Shift with ArrowRight put Photos under Documents, its rows with it") do
  answered.([ "1 documents", "2 project", "3 report", "3 budget", "2 photos", "3 image1", "3 image2" ]) && focused.() == "photos"
end
@page.keyboard.hold(:alt, :shift) { @page.keyboard.type(:left) }
expect("Alt and Shift with ArrowLeft bring it out again") { answered.(start) && focused.() == "photos" }

# A drag with the real mouse: the line between two siblings.
x = take.("budget")
expect("the grip takes Budget up: the row dims to 60% and takes no pressed tint, and nothing has moved") do
  drawn.().values_at("dragging", "held", "at") == [ true, [ "budget", "0.6", clear ], nil ] && shape.() == start &&
    style.(glyph.("budget"), "cursor") == "grabbing"
end
carry.(x, place.(row.("report", arranged))[1] + 3)
expect("over Weekly Report's top edge the line is drawn above it, at its depth") do
  drawn.().values_at("at", "level") == [ %w[report before], "3" ]
end
expect("the line is the original's: 2px in the primary colour on the rows' edge, from where a label of that depth starts to the row's end, over the hairline") do
  drawn.().values_at("line", "edge") == [ [ "110px", "0px", "2px", primary, "1" ], [ "-1px", "31px" ] ]
end
expect("no row shows its moves while one is held") { shown.("budget") == %w[absolute 0 none] && shown.("report") == %w[absolute 0 none] }
let_go.()
expect("the drop moves Budget before Weekly Report, once the host has answered") do
  answered.([ "1 documents", "2 project", "3 budget", "3 report", "1 photos", "2 image1", "2 image2" ])
end
expect("and the line and the dim are gone") { drawn.().values_at("dragging", "held", "at") == [ false, nil, nil ] }

# Where a folder ends the line can stand at three depths, and the pointer's sideways travel chooses.
x = take.("image2")
under = place.(row.("report", arranged))
carry.(x, under[1] + under[3] - 3)
expect("under Weekly Report, the last of Project, the line stands at Image 2's own depth, after Project") do
  drawn.().values_at("at", "level", "line") == [ %w[report after], "2", [ "94px", "0px", "2px", primary, "1" ] ]
end
carry.(x + 20, under[1] + under[3] - 3)
expect("a level's width toward the indent and it stands a level deeper, inside Project") do
  drawn.().values_at("at", "level", "line") == [ %w[report after], "3", [ "110px", "0px", "2px", primary, "1" ] ]
end
carry.(x - 20, under[1] + under[3] - 3)
expect("a level's width the other way and it stands at the top level, after Documents") do
  drawn.().values_at("at", "level", "line") == [ %w[report after], "1", [ "78px", "0px", "2px", primary, "1" ] ]
end
carry.(x + 20, under[1] + under[3] - 3)
let_go.()
expect("dropped at the deeper line, Image 2 is the last of Project: another parent") do
  answered.([ "1 documents", "2 project", "3 budget", "3 report", "3 image2", "1 photos", "2 image1" ])
end

# Onto a folder, a selected one: the drop-target look, and a selection that stays through the move.
click label.("documents", arranged)
expect("a press on Documents selects it, as in the other selecting trees") { selected.("documents", arranged) && look.("documents", arranged)["fill"] == primary }
x = take.("image1")
onto = place.(row.("documents", arranged))
carry.(x, onto[1] + onto[3] / 2)
expect("over the middle of Documents the row is marked, and no line is drawn") do
  drawn.().values_at("at", "line", "level") == [ %w[documents on], nil, "" ]
end
expect("it takes the original's drop-target look: a 2px outline in the primary colour round the row and a 15% tint of it") do
  drawn.().values_at("outline", "fill") == [ [ "solid", "2px", primary, "0px" ], tint ]
end
expect("and, selected, its text colour back, to be read on the tint") { drawn.()["text"] == text_colour }
let_go.()
expect("the drop puts Image 1 under Documents, as its last, and Photos is a file") do
  answered.([ "1 documents", "2 project", "3 budget", "3 report", "3 image2", "2 image1", "1 photos" ]) &&
    attr(row.("photos", arranged), "aria-expanded").nil?
end
expect("Documents is still selected, filled again") { selected.("documents", arranged) && look.("documents", arranged)["fill"] == primary }

# Escape gives a drag up.
x = take.("photos")
onto = place.(row.("project", arranged))
carry.(x, onto[1] + onto[3] / 2)
expect("Photos held over Project marks it") { drawn.()["at"] == %w[project on] }
press "Escape"
expect("Escape ends the drag with nothing marked") { drawn.().values_at("dragging", "held", "at") == [ false, nil, nil ] }
let_go.()
wait 0.5
expect("and nothing is sent") do
  shape.() == [ "1 documents", "2 project", "3 budget", "3 report", "3 image2", "2 image1", "1 photos" ] && attr(arranged, "data-busy").nil?
end

# A folder a person closed stays closed through a move.
click toggle.("project", arranged)
expect("the chevron closes Project") do
  shape.() == [ "1 documents", "2 project", "(budget)", "(report)", "(image2)", "2 image1", "1 photos" ]
end
focus row.("photos", arranged)
@page.keyboard.hold(:alt) { @page.keyboard.type(:up) }
expect("Photos moves above Documents, and Project is still closed on its three rows") do
  answered.([ "1 photos", "1 documents", "2 project", "(budget)", "(report)", "(image2)", "2 image1" ]) &&
    attr(row.("project", arranged), "aria-expanded") == "false"
end
expect("the hairline still stops at the last row showing") { !line.("image1", arranged) && line.("project", arranged) }
expect("every move left the other trees as they were: what was selected and what was open") { elsewhere.() == others }

# A move that cannot be made, asked by a form written by hand: Documents
# under itself. The pilot host answers it like any other, with the tree as
# it was, and Poetry says the row was not moved.
said = -> { js(%(Array.from(document.querySelectorAll('[aria-live="polite"]')).map((region) => region.textContent.trim()).join(" "))) }
js(%((() => { const field = document.querySelector(#{move.("documents", "indent").to_json}).closest("form").querySelector('[data-slot="tree-item-parent"]'); field.value = "documents"; return field.value; })()))
hover label.("documents", arranged)
click move.("documents", "indent")
expect("Documents sent under itself is answered with the tree as it was") do
  50.times { break if said.().include?("Documents was not moved"); sleep 0.1 }
  answered.([ "1 photos", "1 documents", "2 project", "(budget)", "(report)", "(image2)", "2 image1" ]) && said.().include?("Documents was not moved")
end
@page.mouse.move(x: 5, y: 5)

# Busy and refused, set by hand: the pilot host answers every move.
js(%(document.querySelector(#{arranged.to_json}).setAttribute("data-busy", "")))
expect("while a move waits the grip shows a progress cursor") { style.(glyph.("photos"), "cursor") == "progress" }
js(%(document.querySelector(#{arranged.to_json}).removeAttribute("data-busy")))
js(%(document.querySelector(#{%(#{status} [data-slot="tree-status-text"]).to_json}).textContent = "Photos could not be moved. The tree shows the saved order."))
expect("a refused move is said on the status row, in the destructive colour, under the last row") do
  style.(status, "display") == "block" && style.(status, "color") == paint.("var(--destructive)") &&
    place.(status)[1] == place.(row.("image1", arranged))[1] + 32 && text(status).start_with?("Photos could not be moved")
end
expect("the status row is no row of the item's: it takes no hairline, no fill and no row height, and the last row still has no hairline") do
  js(%(getComputedStyle(document.querySelector(#{status.to_json}), "::after").content)) == "none" && style.(status, "backgroundColor") == clear &&
    style.(status, "minHeight") == "auto" && !line.("image1", arranged)
end
js(%(document.querySelector(#{%(#{status} [data-slot="tree-status-text"]).to_json}).textContent = ""))
expect("and is gone once it says nothing") { style.(status, "display") == "none" }

# A status row after a group, which the demo does not hold: one is stood at
# the end of the Library tree, read and taken out.
grouped = js(<<~JS)
  (() => {
    const tree = document.querySelector(#{library.to_json});
    const sets = tree.querySelectorAll('[data-slot="tree-group"]');
    const row = document.createElement("div");
    row.setAttribute("data-slot", "tree-status");
    row.setAttribute("role", "row");
    row.textContent = "Not moved";
    tree.append(row);
    const last = sets[1].querySelector('[data-slot="tree-item"][data-value="shared-documents"]');
    const read = {
      under: getComputedStyle(sets[1]).marginBottom, above: getComputedStyle(row).marginTop,
      gap: Math.round((row.getBoundingClientRect().top - sets[1].getBoundingClientRect().bottom) * 100) / 100,
      line: getComputedStyle(last, "::after").content !== "none"
    };
    row.remove();
    return read;
  })()
JS
expect("a status row after the last group takes no group's space, and the group's last row showing keeps no hairline") do
  grouped.values_at("under", "above", "gap", "line") == [ "0px", "0px", 0, false ]
end
