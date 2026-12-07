# frozen_string_literal: true

# A named field posts its plain text through a hidden input. The disabled
# field is named too, and posts nothing, as a disabled control never does:
# it renders no input that a form would send. Its surface takes no typing.
surface = '[data-slot="react-aria-css-tokenfield-input"]'
disabled = "#{surface}[data-disabled]"
posted = ->(field) { js(%(Array.from(document.querySelectorAll('input[name="#{field}"]')).filter((input) => !input.disabled).length)) }

expect("the Post field posts its text as post[body]") do
  posted.call("post[body]") == 1 && value('input[name="post[body]"]').start_with?("Shipping the new docs with @matt today")
end
expect("the disabled Archived field posts nothing") { posted.call("archived[body]").zero? }
expect("its text still shows, its pills with it") do
  text(disabled).start_with?("Closed by @ada in #triage") && count("#{disabled} [data-slot=\"react-aria-css-tokenfield-token\"]") == 2
end
before = text(disabled)
click disabled
type "x"
expect("typing into it changes nothing") { text(disabled) == before }
