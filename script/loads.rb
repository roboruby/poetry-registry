# frozen_string_literal: true

# What a demo must hold once it has loaded, read from its page at rest: that
# nothing went wrong as it loaded, that every id it names is on the page
# (ADRIFT), that the page has every controller it names (STRAY), and that
# no panel Poetry places would travel to its place (MOVING).
# script/screenshot_registry holds a demo to it as it takes the
# screenshot, or with --check alone; script/axe_registry holds it to the
# same on the visit it audits, when script/prove asks for both.
module Loads
  # What the demo names by id that is not on the page: a mask, a clip, a
  # gradient or a filter in an attribute or an inline style (url(#id)), a
  # <use>, a label's control, the elements that label or describe another.
  # Nothing else says so: the page loads clean, a masked picture is simply
  # not drawn, and a description that is not there is not read. The usual
  # cause is an id made afresh each time it is asked for
  # (poetry_instance_id returns a new one on every call), so the element
  # and its reference never agree; or markup pasted with its ids and
  # without the definitions they name.
  ADRIFT = <<~JS.tr("\n", " ")
    (() => {
      const here = (id) => document.getElementById(id) !== null;
      const adrift = new Set();
      document.getElementById("demo").querySelectorAll("*").forEach((element) => {
        for (const attribute of element.attributes) {
          for (const named of attribute.value.matchAll(/url\\(\\s*["']?#([^"')\\s]+)/g)) {
            if (!here(named[1])) adrift.add(`${attribute.name}="url(#${named[1]})"`);
          }
        }
        for (const attribute of ["aria-labelledby", "aria-describedby"]) {
          (element.getAttribute(attribute) || "").split(/\\s+/).filter(Boolean).forEach((id) => {
            if (!here(id)) adrift.add(`${attribute}="${id}"`);
          });
        }
        if (element.localName === "label" && element.htmlFor && !here(element.htmlFor)) adrift.add(`for="${element.htmlFor}"`);
        const used = element.localName === "use" ? element.getAttribute("href") || element.getAttribute("xlink:href") || "" : "";
        if (used.startsWith("#") && !here(used.slice(1))) adrift.add(`use href="${used}"`);
      });
      return [...adrift];
    })()
  JS

  # The controllers the demo names that Stimulus does not have. An element
  # waits for such a controller without a word, and the demo looks right and
  # does nothing. An item's page has the controllers of that item and of the
  # items it builds on or shows (ItemScripts), as an app that installed it
  # would, so the usual cause is an item used and not declared.
  STRAY = <<~JS.tr("\n", " ")
    (() => {
      const had = window.Stimulus && window.Stimulus.router.modulesByIdentifier;
      const stray = new Set();
      document.getElementById("demo").querySelectorAll("[data-controller]").forEach((element) => {
        element.getAttribute("data-controller").split(/\\s+/).filter(Boolean).forEach((name) => {
          if (!had || !had.has(name)) stray.add(name);
        });
      });
      return [...stray];
    })()
  JS

  # The panels Poetry's popper places whose own transition covers left, top
  # or every property, with a duration above nothing. Poetry writes a
  # panel's left and top when it opens, so such a panel opens over its
  # trigger and travels to its place. The usual cause is a duration-* class
  # with no transition-* class beside it: transition-property starts as
  # all. Each panel is read as it stands and again as if open, since a
  # class may only apply to an open panel, and is left as it was found.
  #
  # A panel opened is the whole page styled again, and a page can hold more
  # than a hundred of them: opened one by one, a large page took longer to
  # answer than the browser waits. So the panels are read PANELS at a time,
  # +from+ the one named, and those of a question are read as they stand,
  # opened together, read again and put back: the page is styled twice for
  # them all.
  PLACED = %(document.querySelectorAll('[data-poetry--core--popper-target~="content"]').length)
  PANELS = 16
  MOVING = <<~JS.tr("\n", " ")
    ((from, count) => {
      const read = (panel) => {
        const style = getComputedStyle(panel);
        const longest = Math.max(...style.transitionDuration.split(",").map((one) => parseFloat(one) * (one.trim().endsWith("ms") ? 1 : 1000)));
        return { slot: panel.getAttribute("data-slot") || panel.tagName.toLowerCase(), property: style.transitionProperty, ms: Math.round(longest) };
      };
      const panels = [...document.querySelectorAll('[data-poetry--core--popper-target~="content"]')].slice(from, from + count);
      const found = panels.map(read);
      const stood = panels.map((panel) => ({ closed: panel.hasAttribute("data-closed"), hidden: panel.hidden, open: panel.hasAttribute("data-open") }));
      panels.forEach((panel) => { panel.removeAttribute("data-closed"); panel.hidden = false; panel.setAttribute("data-open", ""); });
      const opened = panels.map(read);
      panels.forEach((panel, index) => {
        if (stood[index].closed) panel.setAttribute("data-closed", "");
        if (!stood[index].open) panel.removeAttribute("data-open");
        panel.hidden = stood[index].hidden;
      });
      return found.map((one, index) => one.ms >= opened[index].ms ? one : opened[index])
        .filter((panel) => panel.ms > 0 && /(^|, )(all|left|top|inset[a-z-]*)(,|$)/.test(panel.property));
    })
  JS

  module_function

  # What went wrong as the page +name+ loaded, or an id or a controller it
  # names that is not there; nothing when it loaded clean. +problems+ is
  # what Pilot.page gathered by the time the page had settled.
  def wrong(page, name, problems)
    return "#{name}: #{problems.uniq.join("; ")}" if problems.any?

    stray = page.evaluate(STRAY)
    if stray.any?
      return "#{name}: names a controller its page does not have: #{stray.first(3).join(", ")}" \
             "#{" and #{stray.size - 3} more" if stray.size > 3}. Declare the item that ships it: registryDependencies " \
             "when the item's files use it, demoDependencies when only the demo does"
    end

    adrift = page.evaluate(ADRIFT)
    return if adrift.empty?

    "#{name}: names an id that is not on the page: #{adrift.first(3).join(", ")}" \
      "#{" and #{adrift.size - 3} more" if adrift.size > 3}. Give the element and its reference one id " \
      "(memoize poetry_instance_id), or bring the definition the reference names"
  end

  # The panels of the page +name+ that would travel to their place; nothing
  # when none would. It opens every panel and puts it back, so it is read
  # last: after a screenshot, after an audit.
  def travels(page, name)
    moving = (0...page.evaluate(PLACED)).step(PANELS).flat_map { page.evaluate("#{MOVING}(#{_1}, #{PANELS})") }
    moving = moving.map { "#{_1["slot"]} (transition #{_1["property"]}, #{_1["ms"]} ms)" }.uniq
    return if moving.empty?

    "#{name}: a placed panel would travel to its place: #{moving.join(", ")}. Give it transition-none, or a transition that names its properties"
  end

  # Why a page the browser gave up on says nothing.
  def gave_up(error) = "the browser gave up (#{error.class.name.split("::").last}: #{error.message.lines.first.to_s.strip[0, 160]})"

  # How a check of +count+ demos ends, +failures+ being the lines above:
  # whether it passed, and what it has to say.
  def verdict(count, failures)
    return [ true, "#{count} demo#{"s" unless count == 1} load#{"s" if count == 1} clean\n" ] if failures.empty?

    [ false, "#{failures.map { "  #{_1}\n" }.join}#{failures.size} demo#{"s" unless failures.size == 1} did not load clean\n" ]
  end
end
