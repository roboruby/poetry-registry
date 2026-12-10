# frozen_string_literal: true

# The demo has no host to post to: hold every submit back so a click
# stays on the page, and count it.
js(%{(() => {
  window.generatorSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.generatorSubmits += 1; }, true);
})()})

controller = "community--creative-tim-ai-image-generator-01"
part = ->(root, name) { %(##{root} [data-#{controller}-target="#{name}"]) }
read = ->(selector, property) { js("document.querySelector(#{selector.to_json})[#{property.to_json}]") }
submits = -> { js("window.generatorSubmits") }
rest = "ai-image-generator"
done = "ai-image-generator-result"

# At rest, as the original's page: no key, the prompt and Generate off.
expect("at rest the prompt is disabled") { read.(part.(rest, "prompt"), "disabled") }
expect("and so is Generate") { read.(part.(rest, "generate"), "disabled") }
expect("the line asking for a key shows") do
  visible?(part.(rest, "notice")) && text(part.(rest, "notice")) == "Please enter your API key to start generating images"
end
click part.(rest, "generate")
expect("a click on the disabled Generate sends nothing") { submits.call.zero? }

focus part.(rest, "key")
type "sk-test"
expect("a key opens the prompt") { !read.(part.(rest, "prompt"), "disabled") }
expect("and takes the line away") { !visible?(part.(rest, "notice")) }
expect("Generate stays off with no prompt") { read.(part.(rest, "generate"), "disabled") }

# A morph puts the server's attributes back (the prompt off, the line
# shown) and keeps the typed key: the controller applies its state again.
js(%{(() => {
  document.querySelector(#{part.(rest, "prompt").to_json}).disabled = true;
  document.querySelector(#{part.(rest, "notice").to_json}).hidden = false;
  document.querySelector("##{rest}").dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
})()})
wait 0.1
expect("after a morph the prompt is open again and the line gone") do
  !read.(part.(rest, "prompt"), "disabled") && !visible?(part.(rest, "notice"))
end

focus part.(rest, "prompt")
type "   "
expect("a prompt of spaces keeps Generate off") { read.(part.(rest, "generate"), "disabled") }
3.times { press "Backspace" }
type "A lighthouse at dawn"
expect("a prompt turns Generate on") { !read.(part.(rest, "generate"), "disabled") }

click part.(rest, "generate")
expect("Generate sends the form once") { submits.call == 1 }
expect("and reads Generating Image... while it is sent") { text(part.(rest, "generate")) == "Generating Image..." }
expect("with its spinner shown") { visible?("#{part.(rest, "busy")} svg") && read.(part.(rest, "idle"), "hidden") }
expect("and is off meanwhile") { read.(part.(rest, "generate"), "disabled") }
expect("the form says it is busy") { attr(part.(rest, "form"), "aria-busy") == "true" }
shot "pending"

js(%{document.querySelector(#{part.(rest, "form").to_json}).dispatchEvent(new CustomEvent("turbo:submit-end", { bubbles: true }))})
expect("the send over, Generate is back") { text(part.(rest, "generate")) == "Generate Image" && !read.(part.(rest, "generate"), "disabled") }
expect("and the form is not busy") { attr(part.(rest, "form"), "aria-busy").nil? }

focus part.(rest, "key")
7.times { press "Backspace" }
expect("emptying the key closes the prompt and Generate again") do
  read.(part.(rest, "prompt"), "disabled") && read.(part.(rest, "generate"), "disabled") && visible?(part.(rest, "notice"))
end

# Edit & Upload: the dashed well until an image is chosen.
click %(##{rest} [data-slot="tabs-trigger"][data-value="edit"])
expect("the edit tab opens on the empty well") { visible?(part.(rest, "empty")) && !visible?(part.(rest, "editor")) }
expect("which asks for an image") { text(part.(rest, "empty")) == "Upload an image or generate one to start editing" }

js(%{(() => {
  window.generatorBrowsed = 0;
  document.querySelector(#{part.(rest, "file").to_json}).addEventListener("click", (event) => { window.generatorBrowsed += 1; event.preventDefault(); });
})()})
click %(##{rest} [data-action="#{controller}#browse"])
expect("Browse opens the file input's picker") { js("window.generatorBrowsed") == 1 }

js(%{(() => {
  const canvas = document.createElement("canvas");
  canvas.width = 64; canvas.height = 48;
  const drawing = canvas.getContext("2d");
  drawing.fillStyle = "rgb(37, 99, 235)"; drawing.fillRect(0, 0, 64, 48);
  const bytes = Uint8Array.from(atob(canvas.toDataURL("image/png").split(",")[1]), (c) => c.charCodeAt(0));
  const transfer = new DataTransfer();
  transfer.items.add(new File([bytes], "square.png", { type: "image/png" }));
  const input = document.querySelector(#{part.(rest, "file").to_json});
  input.files = transfer.files;
  input.dispatchEvent(new Event("change", { bubbles: true }));
})()})
wait 0.5
preview = part.(rest, "preview")
expect("a chosen image shows the editor") { visible?(part.(rest, "editor")) && !visible?(part.(rest, "empty")) }
expect("with the image in the preview") { attr(preview, "src").to_s.start_with?("data:image/png") && read.(preview, "naturalWidth") == 64 }
expect("and Download takes it") do
  attr(part.(rest, "download"), "href").to_s.start_with?("data:image/png") && attr(part.(rest, "download"), "download") == "square.png"
end
expect("every level reads 100%") { (0..2).all? { |index| text(part.(rest, "level"), nth: index) == "100%" } }

filter = -> { js("document.querySelector(#{preview.to_json}).style.filter") }
thumb = ->(level) { %(##{rest} [data-level="#{level}"] [role="slider"]) }
label = ->(level) { %(##{rest} span[data-level="#{level}"]) }

focus thumb.("brightness")
press "ArrowRight"
expect("a step of Brightness reads 101%") { text(label.("brightness")) == "101%" }
expect("and brightens the preview") { filter.call == "brightness(101%) contrast(100%) saturate(100%)" }
focus thumb.("contrast")
press "Home"
expect("Contrast at its start reads 0%") { text(label.("contrast")) == "0%" }
focus thumb.("saturation")
press "End"
expect("Saturation at its end reads 200%") { text(label.("saturation")) == "200%" }
expect("the preview carries all three") { filter.call == "brightness(101%) contrast(0%) saturate(200%)" }
expect("each thumb says its value as a percentage") { attr(thumb.("saturation"), "aria-valuetext") == "200%" }
js(%{void document.querySelector(#{thumb.("saturation").to_json}).closest('[data-slot="card"]').scrollIntoView({ block: "end" })})
shot "edited"

click %(##{rest} [data-action="#{controller}#reset"])
wait 0.2
expect("Reset puts every label back at 100%") { %w[brightness contrast saturation].all? { text(label.(_1)) == "100%" } }
expect("takes the filter off the preview") { filter.call == "" }
expect("and moves every thumb back to 100") { %w[brightness contrast saturation].all? { attr(thumb.(_1), "aria-valuenow") == "100" } }

# The host's answer: a generated image, rendered by the server.
image = %(##{done} [data-slot="creative-tim-ai-image-generator01-result"] img)
expect("the result shows the generated image") { read.(image, "naturalWidth").to_i.positive? }
expect("with Download linking it for download") do
  attr(%(##{done} [data-slot="creative-tim-ai-image-generator01-result"] a), "href") == "https://picsum.photos/seed/lighthouse/1024/1024" &&
    attr(%(##{done} [data-slot="creative-tim-ai-image-generator01-result"] a), "download") == "ai-generated-image.png"
end
expect("its key and prompt keep Generate on") { !read.(part.(done, "generate"), "disabled") && !visible?(part.(done, "notice")) }
click part.(done, "regenerate")
expect("Regenerate sends the form") { submits.call == 2 }
expect("and Generate shows it is working") { text(part.(done, "generate")) == "Generating Image..." }
expect("while Regenerate is off") { read.(part.(done, "regenerate"), "disabled") }

click %(##{done} [data-slot="tabs-trigger"][data-value="edit"])
expect("the result's edit tab opens on the image") do
  visible?(part.(done, "editor")) && !visible?(part.(done, "empty")) && read.(part.(done, "preview"), "naturalWidth").to_i.positive?
end
