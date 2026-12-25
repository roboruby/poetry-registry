# frozen_string_literal: true

# The Files tree takes several rows. Project and Budget start selected as a
# run (the row Project hides lies between them) and Notes.txt alone: a
# selected row takes the highlight fill, a top border a shade deeper and a
# place above its neighbours, the rows of a run stay square (only the
# tree's first and last rows round their outer corners), and each row's box
# stands in one column and fills once checked. A press, Space and Enter
# select and let go, Shift with a press or an arrow takes a run, the
# chevron opens without selecting, and the look follows every change, in
# the dark scheme too. The Folders tree does not select: it holds no box, a
# press opens a row, a leaf does not darken under the pointer, and the last
# row showing rounds its corners.
files = %([data-slot="tree"][data-selection-mode="multiple"])
folders = %([data-slot="tree"][aria-label="Folders"])
row = ->(value, tree = files) { %(#{tree} [data-slot="tree-item"][data-value="#{value}"]) }
label = ->(value, tree = files) { %(#{row.(value, tree)} [data-slot="tree-item-label"]) }
box = ->(value) { %(#{row.(value)} [data-slot="tree-item-checkbox"]) }
toggle = ->(value) { %(#{row.(value)} [data-slot="tree-item-toggle"]) }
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
      const style = getComputedStyle(document.querySelector(#{row.(value, tree).to_json}));
      return {
        fill: style.backgroundColor, edge: style.borderTopColor, edgeWidth: style.borderTopWidth, layer: style.zIndex,
        top: [style.borderTopLeftRadius, style.borderTopRightRadius],
        bottom: [style.borderBottomLeftRadius, style.borderBottomRightRadius],
        outline: [style.outlineColor, style.outlineOffset]
      };
    })()
  JS
end
box_look = lambda do |value|
  js(%((() => { const style = getComputedStyle(document.querySelector(#{box.(value).to_json})); return [style.width, style.height, style.backgroundColor, style.color, style.borderTopColor]; })()))
end
left = ->(selector) { js(%(Array.from(document.querySelectorAll(#{selector.to_json})).map((element) => Math.round(element.getBoundingClientRect().left)))) }
selected = ->(value) { attr(row.(value), "aria-selected") == "true" && attr(box.(value), "aria-checked") == "true" }
focused = -> { js("document.activeElement.dataset.value") }

highlight = ->(share) { "color-mix(in oklab, var(--ring) #{share}%, var(--background))" }
tint = paint.(highlight.(18))
deep = paint.(highlight.(28))
edge = paint.(highlight.(30))
shade = paint.("color-mix(in oklab, var(--foreground) 6%, var(--background))")
surface = paint.("var(--background)")
ink = paint.("var(--foreground)")
square = %w[0px 0px]
rounded = look.("documents")["top"]

# At rest: the run, the row alone, the boxes.
expect("Project, Budget and Notes.txt start selected, and no other row") do
  %w[project budget notes].all? { selected.(_1) } && %w[documents weekly-report photos].none? { selected.(_1) }
end
expect("the tree's first row rounds its top corners") { rounded.none?("0px") }
expect("a selected row takes the highlight fill, a deeper top border and a place above its neighbours") do
  look.("budget").values_at("fill", "edge", "layer") == [ tint, edge, "20" ] && [ tint, edge ].none?(surface)
end
expect("a row that is not selected keeps the surface, with no place of its own") do
  look.("photos").values_at("fill", "layer") == [ surface, "auto" ]
end
expect("the rows of a run stay square") do
  %w[project budget].all? { look.(_1).values_at("top", "bottom") == [ square, square ] }
end
expect("Notes.txt, the last row, selected alone, rounds its bottom corners only") do
  look.("notes").values_at("fill", "top", "bottom") == [ tint, square, rounded ]
end
expect("a checked box is 18px, filled with the foreground colour, its check in the surface's") do
  box_look.("project") == [ "18px", "18px", ink, surface, ink ]
end
expect("a box that is not checked is an 18px outline on the surface") do
  box_look.("photos") == [ "18px", "18px", surface, surface, paint.("color-mix(in oklab, var(--foreground) 40%, var(--background))") ]
end
expect("the six boxes stand in one column") do
  edges = left.(%(#{files} [data-slot="tree-item"]:not([hidden]) [data-slot="tree-item-checkbox"]))
  edges.size == 6 && edges.uniq.size == 1
end
expect("and the labels indent 12px a level after them") do
  left.(label.("budget")).first - left.(label.("documents")).first == 12
end

# A press selects and lets go, and every row of a selecting tree darkens
# under the pointer, a selected one deeper; a disabled row stays out.
hover label.("budget")
expect("a selected row takes the deeper highlight under the pointer") { look.("budget")["fill"] == deep && deep != tint }
click label.("notes")
expect("a press on Notes.txt lets it go") { !selected.("notes") && look.("notes")["layer"] == "auto" }
expect("a leaf that can be selected darkens under the pointer") { look.("notes")["fill"] == shade && shade != surface }
click label.("notes")
expect("a second press selects it, the deeper highlight under the pointer") { selected.("notes") && look.("notes")["fill"] == deep }
hover label.("documents")
expect("with the pointer gone it keeps the highlight fill, the border and its place") do
  look.("notes").values_at("fill", "edge", "layer") == [ tint, edge, "20" ]
end
click label.("shared")
expect("a press on the disabled row selects nothing") do
  attr(row.("shared"), "aria-selected").nil? && attr(box.("shared"), "aria-checked") == "false" && look.("shared")["fill"] == surface
end

# Shift with a press takes the run from the row last pressed.
click label.("documents")
expect("a press on Documents selects it") { selected.("documents") }
@page.keyboard.hold(:shift) { click label.("photos") }
expect("Shift with a press on Photos selects the run from Documents") do
  %w[documents project budget photos].all? { selected.(_1) }
end
expect("Documents, the first row, keeps its round top corners and has no top border") do
  look.("documents").values_at("top", "bottom", "edgeWidth") == [ rounded, square, "0px" ]
end
hover label.("notes")
expect("Photos joins the run square, with the deeper border over Budget") do
  look.("photos").values_at("fill", "edge", "top", "bottom") == [ tint, edge, square, square ]
end

# The keyboard: Space and Enter select and let go, arrows move.
press "Space"
expect("Space lets Photos go") { focused.() == "photos" && !selected.("photos") && look.("photos")["fill"] == surface }
press "Space"
expect("Space selects it again") { selected.("photos") && look.("photos")["fill"] == tint }
press "ArrowUp"
expect("ArrowUp moves focus to Budget and changes no selection") { focused.() == "budget" && selected.("budget") && selected.("photos") }
expect("the focus outline is the ring's, 2px in") { look.("budget")["outline"] == [ paint.("var(--ring)"), "-2px" ] }
press "Enter"
expect("Enter lets Budget go") { !selected.("budget") && look.("budget")["fill"] == surface }

# Shift with an arrow takes a run and gives it back.
@page.keyboard.hold(:shift) { @page.keyboard.type(:down) }
wait 0.2
expect("Shift with ArrowDown selects Budget with Photos under it") { focused.() == "photos" && selected.("budget") && selected.("photos") }
@page.keyboard.hold(:shift) { @page.keyboard.type(:up) }
wait 0.2
expect("Shift with ArrowUp gives Photos back") do
  selected.("budget") && !selected.("photos") && look.("photos")["fill"] == surface && look.("budget")["fill"] == tint
end

# The chevron opens and closes, and selects nothing.
click toggle.("photos")
expect("the chevron opens Photos and selects nothing") do
  attr(row.("photos"), "aria-expanded") == "true" && !selected.("photos") && !selected.("image-1") && visible?(row.("image-1"))
end
expect("and turns 90 degrees") { js(%(getComputedStyle(document.querySelector(#{"#{toggle.("photos")} svg".to_json})).rotate)) == "90deg" }

# The dark scheme draws every row's top border: a selected row keeps its own.
hover label.("documents")
js(%((document.documentElement.classList.add("dark"), true)))
expect("in the dark scheme a selected row keeps the highlight fill and its deeper border") do
  look.("budget").values_at("fill", "edge") == [ paint.(highlight.(18)), paint.(highlight.(30)) ]
end
expect("and a row that is not selected takes the border token") do
  look.("photos")["edge"] == paint.("var(--border)") && paint.("var(--border)") != paint.(highlight.(30))
end
js(%((document.documentElement.classList.remove("dark"), true)))

# The tree that does not select.
expect("the Folders tree holds no box") { count(%(#{folders} [data-slot="tree-item-checkbox"])) == 0 }
expect("its last row showing, Photos, rounds its bottom corners though hidden rows follow it") do
  look.("photos", folders).values_at("top", "bottom") == [ square, rounded ]
end
expect("a row between the first and the last is square: Poetry's own radius loses") do
  look.("project", folders).values_at("top", "bottom") == [ square, square ]
end
click label.("photos", folders)
expect("a press opens Photos there and selects nothing") do
  attr(row.("photos", folders), "aria-expanded") == "true" && attr(row.("photos", folders), "aria-selected").nil?
end
expect("the round corners move down to Image 2, the new last row") do
  look.("photos", folders)["bottom"] == square && look.("image-2", folders)["bottom"] == rounded
end
hover label.("image-1", folders)
expect("a leaf there does not darken under the pointer: Poetry's own tint loses") { look.("image-1", folders)["fill"] == surface }
hover label.("documents", folders)
expect("and a parent does") { look.("documents", folders)["fill"] == shade }
