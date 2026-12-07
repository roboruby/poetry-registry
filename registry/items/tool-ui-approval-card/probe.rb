# frozen_string_literal: true

# Escape and the approve button swap a card for its receipt at once and
# dispatch :cancel and :confirm. The receipt comes in as the original's
# does: faded, blurred to 8 px and at 95% size, settling over 0.3 s on its
# ease-out curve. With motion reduced (as script/prove runs it) it shows at
# once, still; `script/probe --motion tool-ui-approval-card` checks the
# entrance itself.
card = ->(title) { %(Array.from(document.querySelectorAll('[data-slot="tool-ui-approval-card"]')).find((root) => root.textContent.includes(#{title.to_json}))) }
decided = lambda do |title, label|
  js(<<~JS)
    (() => {
      const root = #{card.call(title)};
      const question = root.querySelector('[data-slot="tool-ui-approval-card-card"]');
      const receipt = root.querySelector('[data-slot="tool-ui-approval-card-receipt"]');
      const shown = receipt.getBoundingClientRect().height > 0;
      return question.hidden && !receipt.hidden && shown && receipt.getAttribute("role") === "status" &&
        receipt.getAttribute("aria-label") === #{label.to_json} && receipt.textContent.includes(#{label.to_json});
    })()
  JS
end

reduced = js(%(matchMedia("(prefers-reduced-motion: reduce)").matches))
note("motion", reduced ? "reduced" : "on")

# Each decision is recorded, and so is how each receipt looks a frame
# after it is shown: its animation's name and timing, its opacity and
# filter.
js(<<~JS)
  (() => {
    window.approvalEvents = [];
    window.approvalEntrances = [];
    ["confirm", "cancel"].forEach((name) => document.addEventListener(`community--tool-ui-approval-card:${name}`, (event) => {
      window.approvalEvents.push([name, event.target.querySelector("h2").textContent.trim()]);
    }));
    new MutationObserver((changes) => changes.forEach(({ target }) => {
      if (target.dataset.slot !== "tool-ui-approval-card-receipt" || target.hidden) return;
      requestAnimationFrame(() => {
        const style = getComputedStyle(target);
        window.approvalEntrances.push({ name: style.animationName, duration: style.animationDuration,
          easing: style.animationTimingFunction, opacity: Number(style.opacity), filter: style.filter,
          blur: style.getPropertyValue("--tw-enter-blur").trim(), scale: style.getPropertyValue("--tw-enter-scale").trim() });
      });
    })).observe(document.body, { attributes: true, attributeFilter: ["hidden"], subtree: true });
    return true;
  })()
JS

focus text: "Deny"
press "Escape"
expect("Escape swaps the first card for its Denied receipt") { decided.call("Deploy to production?", "Denied") }
click text: "Delete"
expect("Delete swaps the destructive card for its Approved receipt") { decided.call("Delete the customer database?", "Approved") }
expect("each decision is dispatched once, :cancel then :confirm") do
  js("window.approvalEvents") == [ [ "cancel", "Deploy to production?" ], [ "confirm", "Delete the customer database?" ] ]
end
press "Escape"
expect("Escape once decided changes nothing") { js("window.approvalEvents").size == 2 }

wait 0.4
entrances = js("window.approvalEntrances")
note("entrances", entrances)
if reduced
  expect("with motion reduced both receipts show at once, still and whole") do
    entrances.size == 2 && entrances.all? { _1["name"] == "none" && _1["opacity"] == 1 && _1["filter"] == "none" }
  end
else
  expect("both receipts come in on the enter animation, 0.3 s on the original's curve") do
    entrances.size == 2 && entrances.all? do |entrance|
      entrance["name"] == "enter" && entrance["duration"] == "0.3s" && entrance["easing"] == "cubic-bezier(0.16, 1, 0.3, 1)"
    end
  end
  expect("from faded, blurred 8 px and at 95% size") do
    entrances.all? { _1["blur"] == "8px" && _1["scale"].to_f.round(2) == 0.95 && _1["opacity"] < 0.9 && _1["filter"].start_with?("blur(") }
  end
  expect("and settle whole and sharp") do
    js(<<~JS)
      Array.from(document.querySelectorAll('[data-slot="tool-ui-approval-card-receipt"]')).filter((receipt) => !receipt.hidden)
        .every((receipt) => { const style = getComputedStyle(receipt); return Number(style.opacity) === 1 && ["none", "blur(0px)"].includes(style.filter); })
    JS
  end
end
