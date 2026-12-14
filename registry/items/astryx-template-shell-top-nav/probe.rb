# frozen_string_literal: true

# The block at rest: the bar named "Lumen storefront navigation" with the
# Lumen heading, the Shop and Brands mega menus, Sale and Service, Search,
# Sign in and Checkout. Shop opens its eight links and its featured card,
# Brands its own, Escape closes a menu back to its trigger. Search's tooltip
# opens on hover and on keyboard focus. Each end button toasts, one of each
# at a time. At a phone's width the bar and its drawer stay inside the frame.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "[data-slot='astryx-template-shell-top-nav']"
bar = "#{block} nav[aria-label='Lumen storefront navigation']"
search = "#{bar} button[aria-label='Search products']"
sign_in = "#{bar} button[data-astryx-template-shell-top-nav-toast='sign-in']"
checkout = "#{bar} button[data-astryx-template-shell-top-nav-toast='checkout']"
phone = js("window.innerWidth").to_i < 768
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
tip_shown = lambda do |words|
  js(<<~JS)
    Array.from(document.querySelectorAll('[data-slot="tooltip-content"]')).some((tip) => {
      const box = tip.getBoundingClientRect();
      return box.width > 0 && box.height > 0 && getComputedStyle(tip).visibility !== "hidden" && tip.textContent.trim() === #{words.to_json};
    })
  JS
end
# The open mega menu's panel: its links as [title, description], its
# featured card's title and link, whether it wears the block's panel
# class, and the two columns' widths.
open_panel = lambda do
  js(<<~JS)
    (() => {
      const panel = Array.from(document.querySelectorAll('[data-slot="popover-content"]')).find((element) => element.hasAttribute("data-open") && element.getBoundingClientRect().width > 0);
      if (!panel) return null;
      const text = (element, slot) => element.querySelector(`[data-slot="astryx-component-top-nav-${slot}"]`)?.textContent.trim();
      const items = panel.querySelector('[data-slot="astryx-component-top-nav-mega-items"]');
      const featured = panel.querySelector('[data-slot="astryx-component-top-nav-mega-featured"]');
      return {
        links: Array.from(items.querySelectorAll('[data-slot="astryx-component-top-nav-mega-item"]')).map((item) => [text(item, "mega-title"), text(item, "mega-description"), item.getAttribute("href")]),
        title: text(featured, "featured-title"),
        classed: panel.classList.contains("astryx-template-shell-top-nav-panel"),
        link: featured.querySelector("a")?.getAttribute("href"),
        itemsWidth: Math.round(items.getBoundingClientRect().width),
        featuredWidth: Math.round(featured.getBoundingClientRect().width)
      };
    })()
  JS
end

unless phone
  # --- at rest ---------------------------------------------------------------

  expect("the bar holds the Lumen heading, Shop, Brands, Sale and Service") do
    visible?("#{bar} [data-slot='astryx-component-top-nav-heading']") &&
      js("Array.from(document.querySelectorAll(#{"#{bar} [data-slot='astryx-component-top-nav-center'] > *".to_json})).map((item) => item.innerText.trim())") == %w[Shop Brands Sale Service]
  end
  expect("the end holds Search products, Sign in and Checkout with its 3") do
    visible?(search) && text(sign_in) == "Sign in" && text(checkout).gsub(/\s+/, " ") == "Checkout 3"
  end
  expect("the content is a column of at most 1100px with a 360px card, then three sections of six tiles") do
    js("document.querySelector(#{"#{block} .astryx-template-shell-top-nav-content".to_json}).getBoundingClientRect().width") <= 1100.5 &&
      js("Math.round(document.querySelector(#{"#{block} .astryx-template-shell-top-nav-content > [data-slot='card']".to_json}).getBoundingClientRect().height)") == 360 &&
      count("#{block} .astryx-template-shell-top-nav-grid") == 3 &&
      js("document.querySelectorAll(#{"#{block} .astryx-template-shell-top-nav-grid > div".to_json}).length") == 18
  end

  # --- the Shop menu ---------------------------------------------------------

  click text: "Shop"
  expect("Shop opens eight links and The Autumn Edit") do
    soon.call do
      (panel = open_panel.call) && panel["links"].size == 8 && panel["links"].first == [ "New Arrivals", "The latest drops", "#" ] &&
        panel["links"].last == [ "Gift Cards", "The perfect present", "#" ] && panel["title"] == "The Autumn Edit" && panel["link"] == "#autumn-edit"
    end
  end
  expect("the panel wears the block's panel class: the links' grid is 520px and the card 240px") do
    (panel = open_panel.call) && panel["classed"] && panel["itemsWidth"] == 520 && panel["featuredWidth"] == 240
  end
  note("the Shop panel", open_panel.call)
  shot("shop-open")
  press "Escape"
  expect("Escape closes it") { soon.call { open_panel.call.nil? } }
  expect("and focus is back on Shop") { soon.call { active.include?("Shop") } }

  # --- the Brands menu -------------------------------------------------------

  click text: "Brands"
  expect("Brands opens eight links and Meet Studio Mara") do
    soon.call do
      (panel = open_panel.call) && panel["links"].size == 8 && panel["links"][4] == [ "Studio Mara", "Modern tailoring", "#" ] &&
        panel["title"] == "Meet Studio Mara" && panel["link"] == "#studio-mara" && panel["itemsWidth"] == 520 && panel["featuredWidth"] == 240
    end
  end
  press "Escape"
  expect("Escape closes Brands") { soon.call { open_panel.call.nil? } }

  # --- Search's tooltip ------------------------------------------------------

  hover search
  expect("Search's tooltip opens on hover") { soon.call { tip_shown.("Search") } }
  hover "#{block} [data-slot='astryx-component-app-shell-content']"
  expect("and shuts when the pointer leaves") { soon.call { !tip_shown.("Search") } }
  3.times do |round|
    js("void document.querySelector(#{search.to_json}).scrollIntoView({ block: 'center' })")
    wait 0.3
    focus search
    expect("its tooltip opens on that focus (round #{round + 1})") { soon.call { tip_shown.("Search") } }
    focus sign_in
    expect("and shuts when focus leaves (round #{round + 1})") { soon.call { !tip_shown.("Search") } }
  end

  # --- the demo toasts -------------------------------------------------------

  click search
  expect("Search shows its toast") { soon.call { toasts.call.include?("Demo: product search would open here") } }
  click search
  expect("a second Search replaces the first toast") { soon.call { toasts.call.count("Demo: product search would open here") == 1 } }
  click sign_in
  expect("Sign in shows its toast") { soon.call { toasts.call.include?("Demo: sign-in would open here") } }
  click checkout
  expect("Checkout shows its toast") { soon.call { toasts.call.include?("Demo: checkout would open here") } }
else
  # --- at a phone's width ----------------------------------------------------

  # Every item of the bar and its toggle lies inside the bar's frame, edge
  # against edge.
  inside = lambda do
    js(<<~JS)
      (() => {
        const bar = document.querySelector(#{"#{block} [data-slot='astryx-component-app-shell-bar']".to_json}).getBoundingClientRect();
        const items = Array.from(document.querySelectorAll(#{"#{block} [data-slot='astryx-component-app-shell-bar'] :is(a, button)".to_json})).filter((item) => item.getBoundingClientRect().width > 0);
        return { count: items.length, outside: items.filter((item) => { const box = item.getBoundingClientRect(); return box.left < bar.left - 0.5 || box.right > bar.right + 0.5; }).map((item) => item.getAttribute("aria-label") || item.textContent.trim()), wide: document.documentElement.scrollWidth > window.innerWidth, overlap: items.map((item) => item.getBoundingClientRect()).sort((a, b) => a.left - b.left).some((box, index, all) => index > 0 && all[index - 1].right > box.left + 0.5), rows: new Set(items.map((item) => { const box = item.getBoundingClientRect(); return Math.round((box.top + box.bottom) / 2 / 8); })).size };
      })()
    JS
  end
  expect("the logo, Search, Sign in, Checkout and the toggle sit on one row inside the bar") { (got = inside.call) && got["count"] >= 4 && got["outside"].empty? && !got["wide"] && got["rows"] == 1 && !got["overlap"] }
  note("the phone bar", inside.call)
  shot("phone-bar")
  toggle = "#{block} [data-slot='astryx-component-app-shell-bar'] button[aria-label*='enu'], #{block} [data-slot='astryx-component-app-shell-bar'] button[aria-controls]"
  click toggle
  expect("the toggle opens the drawer with Shop and Brands inside the frame") do
    soon.call do
      js(<<~JS)
        (() => {
          const drawer = document.querySelector(#{"[data-slot='astryx-component-app-shell-drawer']".to_json});
          if (!drawer) return false;
          const box = drawer.getBoundingClientRect();
          return box.width > 0 && box.left >= -0.5 && box.right <= window.innerWidth + 0.5 && /Shop/.test(drawer.textContent) && /Brands/.test(drawer.textContent);
        })()
      JS
    end
  end
  shot("phone-drawer")
end
