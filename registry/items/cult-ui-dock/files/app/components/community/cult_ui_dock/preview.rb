# frozen_string_literal: true

module Community
  module CultUiDock
    class Preview < Poetry::Core::Preview::Base
      IMAGES = "https://products.ls.graphics/mesh-gradients/images"

      def default
        render_component(label: "Gradients") do |dock|
          dock.with_card(src: "#{IMAGES}/03.-Snowy-Mint_1-p-130x130q80.jpeg", label: "Snowy Mint") do
            embed(Poetry::Ui::Icon::Component.new(name: :circle, class: "size-8"))
          end
          dock.with_divider
          dock.with_card(src: "#{IMAGES}/04.-Hopbush_1-p-130x130q80.jpeg", label: "Hopbush") do
            embed(Poetry::Ui::Icon::Component.new(name: :triangle, class: "size-8"))
          end
        end
      end
    end
  end
end
