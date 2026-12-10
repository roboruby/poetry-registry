# frozen_string_literal: true

module Community
  module CultUiPopover
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |popover|
          popover.with_trigger { "Add Feedback" }
          popover.form do
            safe_join([
              popover.label { "Add Feedback" },
              popover.textarea,
              popover.footer { safe_join([ popover.close_button, popover.submit_button ]) }
            ])
          end
        end
      end

      def menu
        render_component(content_class: "h-48 w-48") do |popover|
          popover.with_trigger { "Quick Actions" }
          safe_join([
            popover.header { "Quick Actions" },
            popover.body { safe_join([ popover.button { "New File" }, popover.button { "Edit Colors" } ]) }
          ])
        end
      end
    end
  end
end
