# frozen_string_literal: true

module Community
  module ManifestStatusBadge
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(status: :processing)
      end

      def delivered
        render_component(status: :delivered, size: :lg)
      end

      def error
        render_component(status: :error, label: "Payment failed")
      end
    end
  end
end
