# frozen_string_literal: true

module Community
  module CultUiHaloInput
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(placeholder: "Display name", "aria-label": "Display name")
      end

      def multiline
        render_component(multiline: true, placeholder: "Notes", input_class: "min-h-[120px]", "aria-label": "Notes")
      end

      def solid
        render_component(translucent: false, placeholder: "Solid fill", "aria-label": "Solid fill")
      end

      def invalid
        render_component(invalid: true, value: "not an email", "aria-label": "Email")
      end

      def disabled
        render_component(disabled: true, value: "Read only for now", "aria-label": "Disabled")
      end
    end
  end
end
