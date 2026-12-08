# frozen_string_literal: true

# lazy: streams the tweet in, as the original does, without the page
# waiting on X. The demo's lazy card has its tweet in the cache already (the
# first card fetched it), so it renders at once with no frame. A tweet the
# cache lacks renders as a skeleton in a Turbo frame whose src is the page;
# the steps stand in for that skeleton with a frame of the lazy card's id
# and watch Turbo load it: the page's answer to that frame's request carries
# the card inside the frame, fetched then, and Turbo swaps it in.
frame = "magicui-client-tweet-card-1668408059125702661-1"

# Three roots: the first card, the lazy one and the Tweet not found box (the
# last card shows the host's block instead).
expect("the lazy card with its tweet in the cache renders at once, in no frame") do
  count("turbo-frame").zero? && count('[data-slot="magicui-client-tweet-card"]') == 3
end

answer = js(<<~JS)
  (async () => {
    const response = await fetch(location.pathname, { headers: { "Turbo-Frame": "#{frame}", Accept: "text/html" } });
    const doc = new DOMParser().parseFromString(await response.text(), "text/html");
    const found = doc.getElementById("#{frame}");
    return [response.status, found?.localName, found?.getAttribute("src"), found?.querySelector('[data-slot="magicui-client-tweet-card"]')?.textContent.includes("dillionverma")];
  })()
JS
expect("the page answers that frame's request with the card inside the frame, and no src") { answer == [ 200, "turbo-frame", nil, true ] }

js(<<~JS)
  (() => {
    const frame = document.createElement("turbo-frame");
    frame.id = "#{frame}";
    frame.className = "contents";
    frame.setAttribute("target", "_top");
    frame.innerHTML = '<div data-probe-skeleton class="h-20 w-full max-w-lg rounded-xl border">Loading the tweet</div>';
    document.querySelector('[data-slot="magicui-client-tweet-card"]').parentElement.prepend(frame);
    frame.setAttribute("src", location.pathname);
    return true;
  })()
JS
wait 3
loaded = js(<<~JS)
  (() => {
    const frame = document.getElementById("#{frame}");
    return [!!frame.querySelector("[data-probe-skeleton]"), frame.hasAttribute("aria-busy"),
            frame.querySelector('[data-slot="magicui-client-tweet-card"]')?.textContent.includes("dillionverma") || false];
  })()
JS
expect("Turbo swaps the skeleton for the card the frame's request brought") { loaded == [ false, false, true ] }
