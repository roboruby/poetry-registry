# frozen_string_literal: true

# A composer tile's remove is a submit button of the form the row sits
# in (the demo wraps its composer in one, as a chat's message form does).
# It submits that form to remove_url: as a DELETE of its attachment:
# _method=delete is the button's own name and value, and the id is in
# the URL, so a plain send carries neither. The page has no server, so
# each submission is held back and read.
js(<<~JS)
  (() => {
    window.__submits = []
    document.addEventListener("submit", (event) => {
      event.preventDefault()
      const form = event.target, by = event.submitter
      const action = new URL(by?.hasAttribute("formaction") ? by.formAction : form.action)
      window.__submits.push({ form: form.id, method: (by?.getAttribute("formmethod") || form.method).toLowerCase(),
                              path: action.pathname, query: action.search,
                              fields: Array.from(new FormData(form, by)).map(([name]) => name) })
    }, true)
  })()
JS
row = '[data-slot="assistant-ui-attachment"][data-source="composer"]'
remove = ->(id) { %(#{row} #attachment_#{id} [data-slot="assistant-ui-attachment-remove"] button) }
submits = -> { js("window.__submits") }

expect("the row holds no form of its own; each remove is a submit button of the composer's form") do
  js(%(document.querySelectorAll('#{row} form, #{row} template').length)).zero? &&
    js(%(document.querySelector('#{remove.call("att_2")}').form?.id)) == "demo-composer" &&
    attr(remove.call("att_2"), "type") == "submit" && attr(remove.call("att_2"), "formmethod") == "post" &&
    js(%(document.querySelector('#{remove.call("att_2")}').formNoValidate))
end
expect("each remove is named by its tooltip") { attr(remove.call("att_2"), "aria-label") == "Remove q3-report.pdf" }
click remove.call("att_2")
expect("a tile's remove sends one POST with _method=delete to remove_url with that attachment's id") do
  entry = submits.call.last
  submits.call.size == 1 && entry["form"] == "demo-composer" && entry["method"] == "post" && entry["path"] == "/attachments" &&
    entry["query"] == "?attachment_id=att_2" && entry["fields"].include?("_method") && !entry["fields"].include?("attachment_id")
end
focus remove.call("att_4")
press "Enter"
expect("Enter on another tile's remove sends that tile's id, once") do
  submits.call.size == 2 && submits.call.last["query"] == "?attachment_id=att_4" && submits.call.last["fields"].include?("_method")
end
js(%(document.getElementById("demo-composer").requestSubmit()))
expect("the form sent without a remove carries no _method and no attachment_id") do
  entry = submits.call.last
  submits.call.size == 3 && entry["path"] == "/messages" && entry["query"] == "" && entry["method"] == "post" &&
    (entry["fields"] & %w[_method attachment_id]).empty?
end
