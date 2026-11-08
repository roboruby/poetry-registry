# frozen_string_literal: true

module Community
  module ManifestAmountInput
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(presets: [ 10, 25, 50, 100 ], value: 50)
      end

      def donation
        render_component(presets: [ 25, 50, 100, 250 ], min: 10, max: 500, step: 5, currency: "USD",
                         label: "Donation Amount", value: 50, confirmable: true)
      end
    end
  end
end
