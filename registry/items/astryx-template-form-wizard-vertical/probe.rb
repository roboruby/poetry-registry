# frozen_string_literal: true

# The block at rest shows Book details beside the rail, Author profile
# done, the tips the step's own, the footer's buttons on the form's
# measure. Focus on a field with tips of its own brings its tips; focus on
# the cover, or out of the form, brings the step's back. An emptied title
# shows no error until Continue, which shows "Enter the title as it should
# appear in the store." under it, focuses it and puts the warning glyph
# and the error status on its step in both steppers; the title typed
# again clears all three. Remove cover takes the art, the Remove button
# and the tools away, focus going to the dropzone, and Continue then
# names the missing cover and focuses its button; a picture chosen keeps
# a cover again. An emptied series holds the series number. Continue with
# the defaults walks to Distribution, where Selected territories shows the
# territories, emptied territories and an emptied release date are named
# and the date takes focus, and the sales model rewrites its words; on to
# Payouts,
# whose Continue names the Stripe account and the agreements and focuses
# Connect Stripe; Connect Stripe flips the dot and the button and Manage
# flips them back. Finalize reads every answer, says Submit for review,
# and refuses it with the confirmation box clear. A display name emptied
# and left by a press on Finalize sends Submit for review back to Author
# profile. Ticked, Submit for review shows its toast once however often it
# is pressed; Cancel and Save & exit show their own, and Back returns a
# step.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

block = "[data-slot='astryx-template-form-wizard-vertical']"
mark = "data-astryx-template-form-wizard-vertical"
panel = ->(index) { "#{block} [#{mark}-panel='#{index}']" }
step = ->(index, stepper = "rail") { "#audiobook-#{stepper} [data-slot='astryx-component-stepper-step'][data-index='#{index}']" }
press_step = ->(index) { click("#{step.(index)} [data-slot='astryx-component-stepper-target']") }
current = -> { js("document.querySelector(\"#audiobook-rail [aria-current='step']\")?.getAttribute('data-index')") }
figure = ->(name) { text("#{block} [#{mark}-figure='#{name}']") }
on_step = ->(index) { current.call == index.to_s && visible?(panel.(index)) }
statuses = lambda do |index|
  js("Array.from(document.querySelectorAll(#{"#{panel.(index)} [data-slot='astryx-component-field-status']".to_json}))" \
     ".filter((status) => status.checkVisibility()).map((status) => status.innerText.trim())")
end
tips = lambda do
  js("Array.from(document.querySelectorAll(#{"#{block} [#{mark}-tip-row]".to_json})).filter((row) => !row.hidden)" \
     ".map((row) => row.textContent.replace(/\\s+/g, ' ').trim())")
end
glyph = ->(index, stepper = "rail") { "#{step.(index, stepper)} [data-slot='astryx-component-stepper-indicator'] svg[data-slot='icon']" }
focused = -> { js("document.activeElement?.id") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
# Writes a field's text as a paste would, then tells the page.
set = lambda do |id, words|
  js("(() => { const field = document.getElementById(#{id.to_json}); field.value = #{words.to_json}; " \
     "field.dispatchEvent(new Event('input', { bubbles: true })); return true; })()")
end
next_button = "#{block} [#{mark}-next]"
back = "#{block} [#{mark}-back]"
book_tips = [ "Everything here feeds search and the store page.", "The cover and title are judged first.",
              "All of it stays editable after publishing." ]
js("(() => { window.__posted = 0; document.addEventListener('submit', (event) => { window.__posted += 1; event.preventDefault() }, true); return true; })()")

# --- at rest -----------------------------------------------------------------

expect("at rest Book details shows, the rail on it") { soon.call { on_step.(1) && !visible?(panel.(0)) } }
expect("Author profile reads as done, its number kept") do
  attr(step.(0), "data-progress") == "completed" && text("#{step.(0)} [data-slot='astryx-component-stepper-indicator']") == "1"
end
expect("the footer reads Back and Continue, Back free") { figure.("next") == "Continue" && attr(back, "aria-disabled").nil? }
expect("at this width the rail shows and the header's stepper and the tips do not") do
  visible?("#audiobook-rail") && !visible?("#audiobook-steps") && !visible?("#{block} [aria-label='Field guidance']")
end
expect("the tips are the step's own") { tips.call == book_tips }
expect("the footer's buttons sit under the form's measure, leaning with the rail") do
  edges = js("(() => { const form = document.querySelector(#{"#{block} form".to_json}).getBoundingClientRect(); " \
             "const back = document.querySelector(#{back.to_json}).getBoundingClientRect(); " \
             "const next = document.querySelector(#{next_button.to_json}).getBoundingClientRect(); " \
             "return [ back.left - form.left, form.right - next.right ]; })()")
  edges.all? { _1.abs <= 1 }
end
expect("each checked field renders once: no template holds a copy of a field") do
  js(%(Array.from(document.querySelectorAll(#{"#{block} template".to_json})).every((template) => !template.content.querySelector('[data-slot="field"]')))) &&
    %w[author-name bio title cover blurb categories series-number territories release-date price agreements confirm].all? do |key|
      js(%(document.querySelectorAll("#audiobook-#{key}").length)) == 1
    end
end

# --- the tips follow focus ---------------------------------------------------------

focus("#audiobook-title")
expect("focus on the title brings its two tips") do
  soon.call { tips.call == [ "Matched against reader searches exactly as typed.", "Leave series and volume out — they have their own fields." ] }
end
focus("#{block} [data-slot='astryx-component-file-input-trigger']")
expect("focus on the cover, which has none, brings the step's back") { soon.call { tips.call == book_tips } }
focus("#audiobook-language")
expect("the language selector names its own") { soon.call { tips.call.first == "The language of the audio, not of this form." } }
focus(next_button)
expect("focus leaving the form brings the step's back") { soon.call { tips.call == book_tips } }

# --- an emptied title ------------------------------------------------------------

set.("audiobook-title", "")
expect("the emptied title shows no error before Continue") { stays.call { statuses.(1).empty? } }
expect("and the cover art takes its name from no title") { attr("#{block} [#{mark}-cover-image]", "alt") == "Current cover art for this book" }
click(next_button)
expect("Continue shows the title's error under it") { soon.call { statuses.(1) == [ "Enter the title as it should appear in the store." ] } }
expect("the title is marked invalid, described by it") do
  attr("#audiobook-title", "aria-invalid") == "true" && attr("#audiobook-title", "aria-describedby").to_s.split.include?("audiobook-title-status")
end
expect("focus moves to the title, and the tips with it") do
  soon.call { focused.call == "audiobook-title" } && soon.call { tips.call.first == "Matched against reader searches exactly as typed." }
end
expect("the step stays, its rail status error with the warning glyph") do
  stays.call { on_step.(1) } && attr(step.(1), "data-status") == "error" && visible?(glyph.(1))
end
expect("the rail names it in error, and so does the header's stepper") do
  attr("#{step.(1)} [data-slot='astryx-component-stepper-target']", "aria-label") == "Go to step 2: Book details, error" &&
    attr(step.(1, "steps"), "data-status") == "error" && js("document.querySelectorAll(#{glyph.(1, "steps").to_json}).length") == 1
end
focus("#audiobook-title")
type("Words She Never Said")
expect("the title typed again clears its error") { soon.call { statuses.(1).empty? && attr("#audiobook-title", "aria-invalid").nil? } }
expect("and the glyph, the number back in its place") do
  soon.call { attr(step.(1), "data-status").nil? } && !visible?(glyph.(1)) &&
    text("#{step.(1)} [data-slot='astryx-component-stepper-indicator']") == "2"
end

# --- the cover ---------------------------------------------------------------------

crop = "#{block} [#{mark}-cover-tool]"
remove = "#{block} [#{mark}-remove-cover]"
click(remove)
expect("Remove cover takes the art and itself away") { soon.call { !visible?("#{block} [#{mark}-cover-card]") && !visible?(remove) } }
expect("focus moves from the vanished button to the dropzone") do
  soon.call { js("document.activeElement?.getAttribute('data-slot')") == "astryx-component-file-input-trigger" }
end
expect("the tools are held and the dropzone asks for a cover") do
  attr(crop, "aria-disabled") == "true" &&
    text("#{block} [data-slot='astryx-component-file-input-prompt']") == "Drop a cover here, or click to browse"
end
click(crop)
expect("a press on the held Crop image shows nothing") { stays.call { toasts.call.empty? } }
click(next_button)
expect("Continue names the missing cover") { soon.call { statuses.(1) == [ "A book cannot go on sale without cover art." ] } }
expect("and focuses the cover's button") do
  soon.call { js("document.activeElement?.getAttribute('data-slot')") == "astryx-component-file-input-trigger" }
end
expect("the cover's group is marked invalid") { attr("#audiobook-cover-art", "aria-invalid") == "true" }
js("(() => { const input = document.getElementById('audiobook-cover'); const files = new DataTransfer(); " \
   "files.items.add(new File(['cover'], 'cover.png', { type: 'image/png' })); input.files = files.files; " \
   "input.dispatchEvent(new Event('change', { bubbles: true })); return true; })()")
expect("a picture chosen keeps a cover again and clears the error") do
  soon.call { statuses.(1).empty? && visible?("#{block} [#{mark}-cover-card]") && visible?(remove) } && attr(crop, "aria-disabled").nil?
end

# --- the series number --------------------------------------------------------------

set.("audiobook-series", "")
expect("an emptied series holds the series number") do
  soon.call { attr("#audiobook-series-number", "aria-disabled") == "true" } && !attr("#audiobook-series-number", "readonly").nil?
end
set.("audiobook-series", "The Aldergate Files")
expect("a series named again frees it") { soon.call { attr("#audiobook-series-number", "aria-disabled").nil? } }

# --- Distribution -----------------------------------------------------------------

click(next_button)
expect("Continue moves to Distribution") { soon.call { on_step.(2) && !visible?(panel.(1)) } }
expect("the rail fills Book details as done") { attr(step.(1), "data-progress") == "completed" }
expect("the tips follow the step") { tips.call.first == "Territory and price take effect at release." }
click(back)
expect("Back returns to Book details") { soon.call { on_step.(1) } }
click(next_button)
expect("and Continue moves on again") { soon.call { on_step.(2) } }
expect("the territories wait for Selected territories") { !visible?("#{block} [#{mark}-territories]") }
click(text: "Selected territories")
expect("Selected territories shows them") { soon.call { visible?("#{block} [#{mark}-territories]") } }
click("#audiobook-territories")
click(text: "Select all")
click(text: "Select all")
press("Escape")
expect("Select all twice empties the territories") do
  soon.call { js("document.querySelectorAll('[data-slot=\"astryx-component-multi-selector-values\"] input[name=\"audiobook[territories][]\"]').length") == 1 }
end
focus("#audiobook-release-date")
js("(() => { document.getElementById('audiobook-release-date').select(); return true; })()")
press("Backspace")
press("Enter")
click(next_button)
expect("Continue names the empty territories and release date") do
  soon.call { statuses.(2) == [ "Choose at least one territory.", "Pick a release date." ] }
end
expect("focus skips the territories, which take none, for the release date") do
  soon.call { focused.call == "audiobook-release-date" } && stays.call { on_step.(2) }
end
expect("the tips follow it there") { soon.call { tips.call.first == "Review takes up to five business days, so leave room." } }
type("October 6, 2026")
press("Enter")
expect("a date typed again clears its error") { soon.call { statuses.(2) == [ "Choose at least one territory." ] } }
click("#audiobook-territories")
click(text: "Canada")
press("Escape")
expect("a territory chosen clears the step") { soon.call { statuses.(2).empty? && attr(step.(2), "data-status").nil? } }
click(text: "Worldwide")
expect("Worldwide hides them again") { soon.call { !visible?("#{block} [#{mark}-territories]") } }
click(text: "Purchase")
expect("Purchase rewrites the sales model's words") do
  soon.call { text("#audiobook-sales-model-desc") == "Readers buy the book outright at your list price." } &&
    value("#audiobook-sales-model-value") == "purchase"
end
click(text: "Both")
expect("Both puts them back") { soon.call { text("#audiobook-sales-model-desc") == "Available to buy and included in the subscription catalog." } }

# --- Payouts: the Stripe account and the agreements ---------------------------------

click(next_button)
expect("Continue moves to Payouts") { soon.call { on_step.(3) } }
expect("the account reads Not linked") { attr("#audiobook-stripe-dot", "aria-label") == "Not linked" && visible?("#audiobook-stripe") }
click(next_button)
expect("Continue names the account and the agreements") do
  soon.call do
    statuses.(3) == [ "Link a Stripe account to receive payouts.",
                      "Accept the Distribution Agreement, Content Policy, Tax certification (W-9 / W-8BEN) to continue." ]
  end
end
expect("focuses Connect Stripe, and stays") { soon.call { focused.call == "audiobook-stripe" } && stays.call { on_step.(3) } }
expect("the rail marks Payouts in error") { attr(step.(3), "data-status") == "error" }
click("#audiobook-stripe")
expect("Connect Stripe links the account: the dot, its words and the button turn") do
  soon.call { attr("#audiobook-stripe-dot", "aria-label") == "Linked" } && attr("#audiobook-stripe-dot", "data-variant") == "success" &&
    visible?("#audiobook-stripe-manage") && !visible?("#audiobook-stripe") &&
    figure.("stripe-note") == "Payouts go to Imogen Hale · **** 4417, on the 15th of each month."
end
expect("focus follows to Manage, and the account's error goes") do
  soon.call { focused.call == "audiobook-stripe-manage" } && soon.call { statuses.(3).size == 1 }
end
click("#audiobook-stripe-manage")
expect("Manage unlinks it again") { soon.call { attr("#audiobook-stripe-dot", "data-variant") == "warning" && visible?("#audiobook-stripe") } }
click("#audiobook-stripe")
[ "Distribution Agreement", "Content Policy", "Tax certification (W-9 / W-8BEN)" ].each { |agreement| click(text: agreement) }
expect("the three agreements ticked clear the step") { soon.call { statuses.(3).empty? && attr(step.(3), "data-status").nil? } }

# --- Finalize -------------------------------------------------------------------------

click(next_button)
expect("Continue moves to Finalize") { soon.call { on_step.(4) } }
expect("whose button reads Submit for review") { figure.("next") == "Submit for review" }
expect("the review reads every answer") do
  {
    "review-title" => "Words She Never Said", "review-author" => "Imogen Hale", "review-series" => "The Aldergate Files, book 2",
    "review-language" => "English", "review-categories" => "Mystery & Thriller, Literary Fiction", "review-availability" => "Worldwide",
    "review-release" => "2026-10-06", "review-price" => "$18.99 usd", "review-advisory" => "None", "review-lending" => "Allowed"
  }.all? { |name, words| figure.(name) == words }
end
click(next_button)
expect("Submit for review with the box clear shows its error") { soon.call { statuses.(4) == [ "Confirm the audio is final before submitting." ] } }
expect("marks the box invalid, described by the error, and focuses it") do
  attr("#audiobook-confirm", "aria-invalid") == "true" &&
    attr("#audiobook-confirm", "aria-describedby").to_s.split.include?("audiobook-confirm-status") &&
    soon.call { focused.call == "audiobook-confirm" }
end
expect("and shows no toast") { toasts.call.empty? }
click(text: "This is the final audio. I understand replacing it restarts review.")
expect("the ticked box drops its error") { soon.call { statuses.(4).empty? && attr("#audiobook-confirm", "aria-invalid").nil? } }

# --- a display name left empty, found by Submit for review ---------------------------

press_step.(0)
expect("a press on Author profile goes back there") { soon.call { on_step.(0) } }
expect("where Back is held") { attr(back, "aria-disabled") == "true" }
click(back)
expect("a press on the held Back does nothing") { stays.call { on_step.(0) } }
set.("audiobook-author-name", "")
press_step.(4)
expect("a press on Finalize leaves Author profile for it, marked in error") do
  soon.call { on_step.(4) } && attr(step.(0), "data-status") == "error" && visible?(glyph.(0))
end
expect("the review names no author") { figure.("review-author") == "—" }
click(next_button)
expect("Submit for review shows Author profile instead, its error showing") do
  soon.call { on_step.(0) } && soon.call { statuses.(0) == [ "Enter the name readers should see." ] }
end
focus("#audiobook-author-name")
type("Imogen Hale")
expect("the name typed again clears it") { soon.call { statuses.(0).empty? && attr(step.(0), "data-status").nil? } }

# --- Submit, Cancel and Save & exit ---------------------------------------------------

press_step.(4)
expect("Finalize again") { soon.call { on_step.(4) } }
submitted = "Demo: your audiobook would be submitted for review here"
click(next_button)
expect("Submit for review shows its toast") { soon.call { toasts.call.include?(submitted) } }
click(next_button)
expect("a second press replaces it") { soon.call { toasts.call.count(submitted) == 1 } && stays.call { toasts.call.count(submitted) == 1 } }
expect("nothing posts while submit_url is nil") { js("window.__posted").to_i.zero? }
click(back)
expect("Back returns to Payouts") { soon.call { on_step.(3) } && figure.("next") == "Continue" }
click(text: "Cancel")
expect("Cancel shows its toast") { soon.call { toasts.call.include?("Demo: leaving the audiobook flow would return you to the app here") } }
click(text: "Save & exit")
expect("Save & exit shows its toast") { soon.call { toasts.call.include?("Demo: the draft would be saved here") } }
