# frozen_string_literal: true

# Attaching files shows each as the original's small muted pill above the
# Attach and Submit row: no frame, the name cut short, no size line, and a
# small remove mark that takes the file away.
actions = '[data-slot="manifest-issue-report-form-actions"]'
pill = "#{actions} [data-slot=file-input-items] > [data-slot=attachment]"

# The attach button shows the original's paperclip before its words, 16px
# and on their line, where the File Input draws an upload mark; the file
# input is still named by the words alone.
button = js(%{(() => {
  const zone = document.querySelector('#{actions} [data-slot="file-input-dropzone"]');
  const prompt = zone.querySelector('[data-slot="file-input-prompt"]');
  const clip = prompt.querySelector("svg").getBoundingClientRect();
  const range = document.createRange();
  range.selectNodeContents(prompt.lastChild);
  const words = range.getBoundingClientRect();
  return { upload: getComputedStyle(zone.querySelector(":scope > svg")).display, clip: [clip.width, clip.height],
           shown: Array.from(zone.querySelectorAll("svg")).filter((svg) => svg.getBoundingClientRect().width > 0).length,
           before: words.left - clip.right, level: Math.abs((clip.top + clip.bottom) / 2 - (words.top + words.bottom) / 2),
           hidden: prompt.querySelector("svg").getAttribute("aria-hidden"),
           name: zone.querySelector('input[type="file"]').labels[0].textContent.replace(/\\s+/g, " ").trim() };
})()})
note("the attach button", button)
expect("the File Input's upload mark is not drawn") { button["upload"] == "none" && button["shown"] == 1 }
expect("the paperclip is 16px square") { button["clip"].all? { (_1 - 16).abs < 0.5 } }
expect("it sits 6px before the words, on their line") { (button["before"] - 6).abs < 0.5 && button["level"] < 2 }
expect("the file input is named by the words alone") { button["name"] == "Attach a file" && button["hidden"] == "true" }

# The keyboard reaches the attach button from the last section, and the
# button draws the focus mark Poetry's buttons do.
focus '[data-slot="accordion-trigger"]', nth: 1
press "Tab"
mark = js(%{(() => {
  const zone = document.querySelector('#{actions} [data-slot="file-input-dropzone"]');
  const ring = document.createElement("span");
  ring.style.color = "var(--ring)";
  zone.append(ring);
  const want = getComputedStyle(ring).color;
  ring.remove();
  const style = getComputedStyle(zone);
  return { on: document.activeElement.type, border: style.borderTopColor, ring: want, shadow: style.boxShadow };
})()})
note("the attach button under keyboard focus", mark)
expect("Tab from the last section reaches the file input") { mark["on"] == "file" }
expect("and the attach button draws the theme's ring") { mark["border"] == mark["ring"] && mark["shadow"].include?("0px 0px 0px 3px") }

js(%{(() => {
  const input = document.querySelector('#{actions} input[type="file"]');
  const transfer = new DataTransfer();
  transfer.items.add(new File(["frame"], "screenshot-of-the-checkout-error.png", { type: "image/png" }));
  transfer.items.add(new File(["log"], "app.log", { type: "text/plain" }));
  input.files = transfer.files;
  input.dispatchEvent(new Event("change", { bubbles: true }));
})()})
wait 0.5
expect("two attached files show as two pills") { count(pill) == 2 }

look = js(%{(() => {
  const pill = document.querySelector('#{pill}');
  const style = getComputedStyle(pill);
  const muted = document.createElement("span");
  muted.style.backgroundColor = "var(--muted)";
  pill.append(muted);
  const want = getComputedStyle(muted).backgroundColor;
  muted.remove();
  const title = pill.querySelector('[data-slot="attachment-title"]');
  return { height: pill.getBoundingClientRect().height, border: style.borderTopWidth, background: style.backgroundColor, muted: want,
           titleWidth: title.getBoundingClientRect().width, titleCut: title.scrollWidth > title.clientWidth,
           description: getComputedStyle(pill.querySelector('[data-slot="attachment-description"]')).display };
})()})
note("the first pill", look)
expect("a pill is one short line, as tall as the original's") { look["height"] <= 26 }
expect("it has no frame") { look["border"] == "0px" }
expect("it sits on the muted colour") { look["background"] == look["muted"] }
expect("a long name is cut at 100px") { look["titleWidth"] <= 100 && look["titleCut"] }
expect("no size line shows under the name") { look["description"] == "none" }
shot "attached"

click "#{pill} [data-upload-action=remove]"
expect("its remove mark takes the file away") { count(pill) == 1 }
