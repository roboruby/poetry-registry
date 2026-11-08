# frozen_string_literal: true

module Community
  module CultUiRollingNumber
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(value: 1000)
      end

      def precision
        render_component(value: 14.5678, precision: 2)
      end

      def currency
        render_component(value: 10, format: { style: "currency", currency: "USD" })
      end
    end
  end
end
