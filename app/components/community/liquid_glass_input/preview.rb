# frozen_string_literal: true

module Community
  module LiquidGlassInput
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(type: "email", placeholder: "Email", clear_label: "Clear email", "aria-label": "Email")
      def website = render_component(start: "https://", value: "example.com", "aria-label": "Website")
      def ending = render_component(end: ".com", placeholder: "yourname", "aria-label": "Domain")
      def small = render_component(size: :sm, placeholder: "Small", "aria-label": "Small")
      def large = render_component(size: :lg, placeholder: "Large", "aria-label": "Large")
      def tinted = render_component(material: :tinted, value: "Tinted", class: "bg-primary text-primary-foreground", "aria-label": "Tinted")
      def not_clearable = render_component(clearable: false, value: "No clear button", "aria-label": "Note")
      def disabled = render_component(disabled: true, value: "Disabled", "aria-label": "Disabled")

      def with_messages
        render_component(type: "email", required: true, "aria-label": "Email") do |input|
          input.with_error(match: :value_missing) { "Enter your email address." }
          input.with_error(match: :type_mismatch) { "Enter a valid email address." }
        end
      end
    end
  end
end
