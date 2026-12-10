# frozen_string_literal: true

module Community
  module CultUiBgMedia
    class Preview < Poetry::Core::Preview::Base
      VIDEO = "https://openaicomproductionae4b.blob.core.windows.net/production-twill-01/c74791d0-75d2-48e6-acae-96d13bc97c56/paper-planes.mp4"
      IMAGE = "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='16' height='9'><rect width='16' height='9' fill='gray'/></svg>"

      def default
        render_component(type: :video, src: VIDEO, class: "h-[420px] max-h-none min-h-0 lg:min-h-0")
      end

      def image
        render_component(type: :image, src: IMAGE, alt: "A grey plate", variant: :dark, class: "h-[420px] max-h-none min-h-0 lg:min-h-0")
      end
    end
  end
end
