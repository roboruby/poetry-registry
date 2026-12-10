# frozen_string_literal: true

# The demo has no server to post to: hold every submit back so a click stays
# on the page, and count them.
js(%{(() => {
  window.videoSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.videoSubmits += 1; }, true);
})()})

rest = "#ai-video-generator"
key = %(#{rest} input[name="video[api_key]"])
prompt = %(#{rest} textarea[name="video[prompt]"])
generate = %(#{rest} button[type="submit"][data-community--creative-tim-ai-video-generator-01-target="generate"])
panel = %(#{rest} [data-community--creative-tim-ai-video-generator-01-target="panel"])
key_panel = %(#{rest} [data-community--creative-tim-ai-video-generator-01-target="keyPanel"])
disabled = ->(selector) { js("document.querySelector(#{selector.to_json}).disabled") }

# At rest, as the original opens: no key, so no prompt and no Generate.
expect("the prompt is disabled until a key is typed") { disabled.(prompt) }
expect("Generate is disabled") { disabled.(generate) }
expect("the panel asks for an API key") { visible?(key_panel) && text(key_panel).include?("Please enter your API key") }
expect("the list says no videos yet") { text(rest).include?("No videos generated yet") }
expect("the processing panel is hidden") { !visible?(panel) }
click generate
expect("a click on the disabled Generate posts nothing") { js("window.videoSubmits").zero? }

focus key
type "sk-test"
expect("a key opens the prompt") { !disabled.(prompt) }
expect("and the panel asking for one leaves") { !visible?(key_panel) }
expect("Generate stays disabled while the prompt is empty") { disabled.(generate) }

focus prompt
type "   "
expect("a prompt of spaces keeps Generate disabled") { disabled.(generate) }
js("document.querySelector(#{prompt.to_json}).select()")
type "A drone shot over a city"
expect("a key and a prompt enable Generate") { !disabled.(generate) }

click generate
expect("Generate posts the form once") { js("window.videoSubmits") == 1 }
expect("the block is pending at once") { attr(rest, "data-busy") == "" }
expect("Generate reads Generating Video... and is disabled") { text(generate) == "Generating Video..." && disabled.(generate) }
expect("the processing panel shows, its bar sliding with no amount") do
  visible?(panel) && text(panel).include?("Processing video generation...") &&
    attr(%(#{panel} [role="progressbar"]), "aria-valuenow").nil?
end
expect("the bar wears Creative Tim's track") do
  js(%{getComputedStyle(document.querySelector(#{"#{panel} [data-slot=\"progress-track\"]".to_json})).height}) == "8px"
end
expect("the prompt is held read-only, so the post still carries it") do
  js("document.querySelector(#{prompt.to_json}).readOnly") &&
    js(%{new FormData(document.querySelector("#{rest} form")).get("video[prompt]")}) == "A drone shot over a city"
end
expect("and dimmed as the original's disabled prompt is") { js("getComputedStyle(document.querySelector(#{prompt.to_json})).opacity") == "0.5" }

js(%{document.querySelector("#{rest} form").dispatchEvent(new CustomEvent("turbo:submit-end", { bubbles: true, detail: { success: true } }))})
expect("when the submit ends the form is ready again") do
  attr(rest, "data-busy").nil? && text(generate) == "Generate Video" && !disabled.(generate) && !visible?(panel)
end

js("document.querySelector(#{key.to_json}).select()")
press "Backspace"
expect("clearing the key closes the prompt and asks for it again") { disabled.(prompt) && visible?(key_panel) }

# The host's list and a run it is part way through.
history = "#ai-video-generator-history"
entry = ->(id) { %(#{history} button[data-video-id="#{id}"]) }
preview = ->(id) { %(#{history} [data-community--creative-tim-ai-video-generator-01-target="preview"][data-video-id="#{id}"]) }
expect("a run the server renders holds Generate and Generate New") do
  attr(history, "data-busy") == "" &&
    js(%{[...document.querySelectorAll('#{history} button[type="submit"]')].every((button) => button.disabled)})
end
expect("its panel shows the host's 45%") do
  text(%(#{history} [data-community--creative-tim-ai-video-generator-01-target="panel"])).include?("45%") &&
    attr(%(#{history} [role="progressbar"]), "aria-valuenow") == "45"
end
expect("three videos, the newest chosen and in the preview") do
  count(%(#{history} button[data-video-id])) == 3 && attr(entry.(3), "aria-pressed") == "true" &&
    visible?(preview.(3)) && !visible?(preview.(2))
end

toggle = ->(id) { "#{preview.(id)} [data-video-toggle]" }
expect("the play button is named Play video") { attr(toggle.(3), "aria-label") == "Play video" }
expect("the video's source waits for the first play") { attr("#{preview.(3)} video", "src").nil? }
click toggle.(3)
expect("play starts the video and the button turns to Pause") do
  !js("document.querySelector(#{"#{preview.(3)} video".to_json}).paused") && attr(toggle.(3), "aria-label") == "Pause video" &&
    visible?(%(#{toggle.(3)} [data-video-icon="pause"])) && !visible?(%(#{toggle.(3)} [data-video-icon="play"]))
end
expect("the source is loaded on that play") { attr("#{preview.(3)} video", "src").to_s.end_with?("flower.mp4") }
click toggle.(3)
expect("a second press pauses it") do
  js("document.querySelector(#{"#{preview.(3)} video".to_json}).paused") && attr(toggle.(3), "aria-label") == "Play video"
end

click toggle.(3)
click entry.(2)
expect("choosing a video swaps the preview") do
  attr(entry.(2), "aria-pressed") == "true" && attr(entry.(3), "aria-pressed") == "false" &&
    visible?(preview.(2)) && !visible?(preview.(3)) && text(preview.(2)).include?("Waves rolling onto a quiet beach")
end
expect("the video that was playing is paused as it leaves") { js("document.querySelector(#{"#{preview.(3)} video".to_json}).paused") }
expect("the chosen entry wears the primary border") do
  js(%{getComputedStyle(document.querySelector(#{entry.(2).to_json}).closest('[data-slot="card"]')).borderTopColor}) ==
    js(%{getComputedStyle(document.querySelector(#{generate.to_json})).backgroundColor})
end

focus entry.(1)
press "Enter"
expect("Enter on an entry chooses it from the keyboard") do
  attr(entry.(1), "aria-pressed") == "true" && visible?(preview.(1)) && text(preview.(1)).include?("Animated")
end
expect("no Generate New was posted along the way") { js("window.videoSubmits") == 1 }
