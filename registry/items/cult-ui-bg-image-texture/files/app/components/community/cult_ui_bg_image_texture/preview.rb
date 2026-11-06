# frozen_string_literal: true

module Community
  module CultUiBgImageTexture
    class Preview < Poetry::Core::Preview::Base
      TILE = "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='8' height='8'><path d='M0 0h1v1H0z' fill='gray'/></svg>"

      def default
        render_component(src: TILE, class: "rounded-lg border p-6") { "Content above a dotted texture." }
      end

      def faint
        render_component(src: TILE, opacity: 0.15, class: "h-32 rounded-lg border")
      end
    end
  end
end
