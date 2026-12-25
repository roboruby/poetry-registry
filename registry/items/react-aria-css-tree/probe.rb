# frozen_string_literal: true

# The Files tree takes several rows. Weekly Report and Budget start selected
# as a run and Photos alone: a selected row fills with the primary colour,
# a run squares the corners between its rows and keeps a faint hairline
# there, and each row's box stands in one column and inverts once checked.
# A press, Space and Enter select and let go, Shift with a press or an
# arrow takes a run, the chevron opens without selecting, and the look
# follows every change. The Folders tree does not select: it holds no box,
# a press opens a row, and the hairline stops at the last row showing.
files = %([data-slot="tree"][data-selection-mode="multiple"])
folders = %([data-slot="tree"][aria-label="Folders"])
row = ->(value, tree = files) { %(#{tree} [data-slot="tree-item"][data-value="#{value}"]) }
label = ->(value, tree = files) { %(#{row.(value, tree)} [data-slot="tree-item-label"]) }
box = ->(value) { %(#{row.(value)} [data-slot="tree-item-checkbox"]) }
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
look = lambda do |value|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{row.(value).to_json});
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
selected = ->(value) { attr(row.(value), "aria-selected") == "true" && attr(box.(value), "aria-checked") == "true" }
focused = -> { js("document.activeElement.dataset.value") }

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
