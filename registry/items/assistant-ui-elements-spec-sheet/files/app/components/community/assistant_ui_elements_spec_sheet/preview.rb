# frozen_string_literal: true

module Community
  module AssistantUiElementsSpecSheet
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          title: "Framework Laptop 13",
          subtitle: "Configured for development",
          rows: [ { label: "Processor", value: "AMD Ryzen 7 7840U" }, { label: "Memory", value: "32 GB DDR5" }, { label: "Price", value: "$1,469", emphasis: true } ],
          visible_count: 3,
          id: "spec_1"
        )
      end
    end
  end
end
