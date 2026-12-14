# frozen_string_literal: true

module Community
  module KiboUiImageCrop
    class Preview < Poetry::Core::Preview::Base
      PHOTO = "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800"

      def default
        render_component(aspect: 1, picker: true, max_image_size: 1024 * 1024, content_class: "max-w-md")
      end

      def free
        render_component(src: PHOTO, alt: "Mountain peaks over a sea of clouds", content_class: "max-w-md")
      end

      def circular
        render_component(src: PHOTO, aspect: 1, circular: true, keep_selection: true, picker: true)
      end

      def bounded
        render_component(src: PHOTO, min_width: 80, min_height: 80, max_width: 300, max_height: 200)
      end

      def in_a_form
        render_component(src: PHOTO, aspect: 16.0 / 9, name: "photo[crop]")
      end
    end
  end
end
