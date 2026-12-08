# Row actions and link cards: while nothing is selected Enter or a press
# acts; once a card is selected they toggle; a link card follows its link.
js(<<~JS)
  (() => {
    window.__acted = [];
    window.__followed = [];
    document.addEventListener("community--react-aria-css-gridlist:action", (e) => window.__acted.push(e.detail.value + " " + e.detail.href));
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
photos = '[aria-label="Photos"]'
card = ->(grid, value) { %(#{grid} [data-value="#{value}"]) }
selected = -> { js(%(Array.from(document.querySelectorAll('#{photos} [data-selected]'), (c) => c.dataset.value))) }

focus card.(photos, "lake")
press "Enter"
expect("with cards selected, Enter selects instead of acting") { selected.() == %w[lake valley stars] && js("window.__acted").empty? }
press "Escape"
expect("Escape clears the selection") { selected.().empty? }
press "Enter"
expect("with nothing selected, Enter dispatches the card's action") { js("window.__acted") == [ "lake null" ] && selected.().empty? }
press " "
expect("Space selects it") { selected.() == %w[lake] }
click card.(photos, "concert") + ' [data-slot="react-aria-css-gridlist-title"]'
expect("with a card selected, a press toggles instead of acting") { selected.() == %w[lake concert] && js("window.__acted").size == 1 }
press "Escape"
click card.(photos, "valley") + ' [data-slot="react-aria-css-gridlist-title"]'
expect("with nothing selected, a press acts") { js("window.__acted") == [ "lake null", "valley null" ] && selected.().empty? }
click card.(photos, "valley") + ' [data-slot="checkbox"]'
expect("the checkbox still selects") { selected.() == %w[valley] && js("window.__acted").size == 2 }

stack = '[aria-label="Stacked photos"]'
expect("a link card says it is one") { attr(card.(stack, "lake"), "data-href") == "#photo-lake" && js(%(getComputedStyle(document.querySelector('#{card.(stack, "lake")}')).cursor)) == "pointer" }
click card.(stack, "valley") + ' [data-slot="react-aria-css-gridlist-title"]'
expect("pressing a link card dispatches its action and presses a real link to its address") { js("window.__followed") == [ "#photo-valley" ] && js("window.__acted").last == "valley #photo-valley" }
focus card.(stack, "lake")
press "Enter"
expect("Enter follows it too") { js("window.__followed") == [ "#photo-valley", "#photo-lake" ] }
js(%((() => { document.addEventListener("community--react-aria-css-gridlist:action", (e) => e.preventDefault(), { once: true }); return true })()))
press "Enter"
expect("a listener that prevents the action keeps the link from being followed") { js("window.__followed").size == 2 && js("window.__acted").size == 5 }
