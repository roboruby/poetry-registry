# frozen_string_literal: true

module Community
  module ManifestProgressSteps
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def finished
        render_component(steps: [ { label: "Order received", status: "completed" }, { label: "Shipped", status: "completed" }, { label: "Delivered", status: "completed" } ])
      end
    end
  end
end
