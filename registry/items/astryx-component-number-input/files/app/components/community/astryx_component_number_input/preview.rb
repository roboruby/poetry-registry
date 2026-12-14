# frozen_string_literal: true

module Community
  module AstryxComponentNumberInput
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "preview-quantity", name: "quantity", label: "Quantity", value: 0, placeholder: "Enter quantity",
                         value_format: "%{value} items", steppers: true)
      end

      def bounded
        render_component(id: "preview-progress", name: "progress", label: "Progress", value: 75, min: 0, max: 100, units: "%",
                         clear: true)
      end

      def described
        render_component(id: "preview-team", name: "team", label: "Team Size", value: 3, min: 1, max: 50, placeholder: "1–50",
                         description: "Number of people on the team", integer_only: true)
      end

      def error
        render_component(id: "preview-budget", label: "Budget", value: -5, status: :error, status_message: "Must be a positive amount")
      end

      def disabled
        render_component(id: "preview-locked", label: "Quantity", value: 4, steppers: true, disabled: true,
                         disabled_message: "Editing is locked while the order is processing")
      end

      def formatted
        render_component(id: "preview-price", name: "price", label: "List price", value: 19, min: 0.99, max: 99,
                         value_format: "$%{value}", fraction_digits: 2, width: 200)
      end

      def alone
        render_component(id: "preview-seats", label: "Seats", labelled_by: "preview-seats-heading", value: 2, size: :sm, steppers: true)
      end
    end
  end
end
