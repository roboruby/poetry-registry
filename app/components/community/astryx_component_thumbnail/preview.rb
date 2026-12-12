# frozen_string_literal: true

module Community
  module AstryxComponentThumbnail
    class Preview < Poetry::Core::Preview::Base
      # A small picture drawn inline, so the previews load nothing.
      PICTURE = "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64'%3E%3Crect width='64' " \
                "height='64' fill='%23cfe0ee'/%3E%3Cpath d='M0 48 20 26l12 12 10-8 22 18v16H0z' fill='%2390a4b8'/%3E%3C/svg%3E"

      def default = render_component(src: PICTURE, alt: "Mountains at dusk", label: "mountains.jpg")
      def placeholder = render_component(label: "photo.jpg")
      def skeleton = render_component(label: "uploading.jpg", loading: true)
      def uploading = render_component(src: PICTURE, alt: "Mountains at dusk", label: "mountains.jpg", loading: true)

      def removable
        render_component(src: PICTURE, alt: "Mountains at dusk", label: "mountains.jpg", button: true, removable: true,
                         show_remove_on: :always)
      end

      def link = render_component(src: PICTURE, alt: "Mountains at dusk", label: "mountains.jpg", href: "#mountains")
      def disabled =render_component(src: PICTURE, alt: "Mountains at dusk", label: "mountains.jpg", removable: true, disabled: true)
    end
  end
end
