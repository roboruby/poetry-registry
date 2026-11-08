# frozen_string_literal: true

module Community
  module AssistantUiNumberRoll
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(value: 1_284)
      end

      def compact
        render_component(value: 1_100, format: { notation: "compact" })
      end

      def currency
        render_component(value: 2_499.5, format: { style: "currency", currency: "USD" })
      end
    end
  end
end
