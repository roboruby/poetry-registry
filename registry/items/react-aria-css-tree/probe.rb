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
# selected rows keeps its round corners at a group's edge.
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
