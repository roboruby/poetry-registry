# frozen_string_literal: true

module Community
  module CultUiPopoverForm
    class Preview < Poetry::Core::Preview::Base
      # The Feedback trigger: a textarea, the dashed footer and Submit.
      def default
        render_component(show_close_button: true, submit_shortcut: true, success_title: "Feedback Received") do |popover|
          popover.helpers.safe_join([
                                      popover.helpers.poetry_textarea(name: "feedback", placeholder: "Feedback", required: true,
                                                                      autofocus: true, "aria-label": "Feedback",
                                                                      class: "h-32 resize-none border-0 shadow-none"),
                                      popover.helpers.tag.div(class: "relative flex h-12 items-center px-[10px]") do
                                        popover.helpers.safe_join([ popover.separator, popover.cut_outs, popover.submit_button(text: "Submit") ])
                                      end
                                    ])
        end
      end

      # Rendered open, posting to the app, at 320 by 192.
      def open_posting
        render_component(open: true, url: "/newsletter", title: "Newsletter Signup", width: 320) do |popover|
          popover.helpers.tag.div(class: "p-4") { popover.submit_button(text: "Subscribe") }
        end
      end
    end
  end
end
