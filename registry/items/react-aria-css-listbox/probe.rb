# Layouts and their arrow keys, link items, item actions and load-more.
list = ->(label) { %([role="listbox"][aria-label="#{label}"]) }
item = ->(label, value) { %(#{list.(label)} [data-value="#{value}"]) }
box = ->(label, value) { js(%((() => { const b = document.querySelector('#{item.(label, value)}').getBoundingClientRect(); return [Math.round(b.left), Math.round(b.top), Math.round(b.width)]; })())) }
focused = -> { js("document.activeElement.dataset.value") }
selected = ->(label) { js(%(Array.from(document.querySelectorAll('#{list.(label)} [data-selected]'), (i) => i.dataset.value))) }

# The horizontal stack: one row, every arrow moves along it.
expect("the horizontal list is one row") { box.("Shirt size", "xs")[1] == box.("Shirt size", "xl")[1] && box.("Shirt size", "s")[0] > box.("Shirt size", "xs")[0] }
focus item.("Shirt size", "s")
press "ArrowRight"
expect("ArrowRight moves to the next size") { focused.() == "m" }
press "ArrowDown"
expect("ArrowDown moves on too, as the original's does") { focused.() == "l" }

# The grid: two columns; Left and Right step, Up and Down go by position.
expect("the grid has two columns") { box.("Destinations", "kyoto")[1] == box.("Destinations", "lisbon")[1] && box.("Destinations", "oaxaca")[0] == box.("Destinations", "kyoto")[0] }
focus item.("Destinations", "kyoto")
press "ArrowDown"
expect("ArrowDown goes to the item below") { focused.() == "oaxaca" }
press "ArrowRight"
expect("ArrowRight goes to the next item") { focused.() == "cusco" }
press "ArrowUp"
expect("ArrowUp goes to the item above") { focused.() == "lisbon" }
press " "
expect("Space toggles it") { selected.("Destinations") == %w[kyoto] }

# The horizontal grid: two rows of 160px columns; Up and Down step.
expect("the horizontal grid flows down two rows, then across") do
  spring, summer, autumn = box.("Seasons", "spring"), box.("Seasons", "summer"), box.("Seasons", "autumn")
  spring[0] == summer[0] && summer[1] > spring[1] && autumn[1] == spring[1] && spring[2] == 160
end
focus item.("Seasons", "spring")
press "ArrowRight"
expect("ArrowRight goes to the item to the right") { focused.() == "autumn" }
press "ArrowDown"
expect("ArrowDown goes to the next item") { focused.() == "winter" }

# Links: never selected; a press, Enter or Space act and follow the link.
js(<<~JS)
  (() => {
    window.__acted = [];
    window.__followed = [];
    document.addEventListener("community--react-aria-css-listbox:action", (e) => window.__acted.push(e.detail.value + " " + e.detail.href));
    // A pressed link is recorded, then kept from leaving the page.
    document.addEventListener("click", (e) => {
      const link = e.target.closest && e.target.closest("a[href]");
      if (!link) return;
      if (!e.defaultPrevented) window.__followed.push(link.getAttribute("href"));
      e.preventDefault();
    }, true);
    return true;
  })()
JS
expect("a link item is a link and an option") { js(%(document.querySelector('#{item.("Help", "guides")}').matches('a[href="#guides"][role="option"]'))) && js(%(getComputedStyle(document.querySelector('#{item.("Help", "guides")}')).cursor)) == "pointer" }
click item.("Help", "reference")
expect("a press dispatches the action and follows the link") { js("window.__acted") == [ "reference #reference" ] && js("window.__followed") == [ "#reference" ] }
focus item.("Help", "guides")
press "Enter"
expect("so does Enter") { js("window.__followed") == [ "#reference", "#guides" ] }
press "ArrowDown"
press " "
expect("and Space") { js("window.__followed").last == "#reference" && js("window.__acted").size == 3 }

# Actions: lead while nothing is selected, then a press toggles.
click item.("Files", "photos")
expect("a press with nothing selected acts") { js("window.__acted").last == "photos null" && selected.("Files").empty? }
press " "
expect("Space selects") { selected.("Files") == %w[photos] }
click item.("Files", "music")
expect("with something selected a press toggles") { selected.("Files") == %w[photos music] && js("window.__acted").size == 4 }
press "Enter"
expect("and so does Enter") { selected.("Files") == %w[photos] && js("window.__acted").size == 4 }

# Load more: the sentinel near view asks, options before it answer.
sandwich = list.("Sandwich contents")
loader = "#{sandwich} [data-slot=\"react-aria-css-listbox-loader\"]"
expect("the short list asks for more at once and shows the spinner") { attr(sandwich, "aria-busy") == "true" && js(%(document.querySelector('#{loader}').checkVisibility())) }
js(<<~JS)
  (() => {
    window.__asked = 0;
    document.addEventListener("community--react-aria-css-listbox:load-more", () => window.__asked += 1);
    const list = document.querySelector('#{sandwich}');
    const model = list.querySelector('[data-value="mayo"]');
    const sentinel = list.querySelector('[data-slot="react-aria-css-listbox-sentinel"]');
    const more = Array.from({ length: 20 }, (_, n) => {
      const option = model.cloneNode(true);
      option.dataset.value = "extra-" + n;
      option.querySelector('[data-slot="react-aria-css-listbox-label"]').textContent = "Extra " + n;
      return option;
    });
    sentinel.before(...more);
    return true;
  })()
JS
wait 0.4
expect("new options end the wait and hide the spinner") { attr(sandwich, "aria-busy").nil? && !js(%(document.querySelector('#{loader}').checkVisibility())) && js("window.__asked") == 0 }
js(%((() => { const list = document.querySelector('#{sandwich}'); list.scrollTop = list.scrollHeight; return true })()))
wait 0.4
expect("scrolling to the end asks again") { js("window.__asked") == 1 && attr(sandwich, "aria-busy") == "true" && js(%(document.querySelector('#{loader}').checkVisibility())) }
js(%((() => { document.querySelector('#{sandwich} [data-slot="react-aria-css-listbox-sentinel"]').remove(); return true })()))
wait 0.4
expect("removing the sentinel ends loading") { attr(sandwich, "aria-busy").nil? && !js(%(document.querySelector('#{loader}').checkVisibility())) && js("window.__asked") == 1 }
