# frozen_string_literal: true

module Community
  module AssistantUiElementsImageGeneration
    class Preview < Poetry::Core::Preview::Base
      def done
        render_component(prompt: "A quiet harbour at dusk, in watercolour", generating: false, regenerate_url: "/images/7/regenerate")
      end

      def generating
        render_component(prompt: "A quiet harbour at dusk, in watercolour", generating: true, regenerate_url: "/images/7/regenerate")
      end

      def without_regenerate
        render_component(prompt: "Isometric bakery storefront, pastel", generating: false)
      end
    end
  end
end
