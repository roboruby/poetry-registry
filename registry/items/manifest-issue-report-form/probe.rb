# frozen_string_literal: true

# Attaching files shows each as the original's small muted pill above the
# Attach and Submit row: no frame, the name cut short, no size line, and a
# small remove mark that takes the file away.
actions = '[data-slot="manifest-issue-report-form-actions"]'
pill = "#{actions} [data-slot=file-input-items] > [data-slot=attachment]"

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
