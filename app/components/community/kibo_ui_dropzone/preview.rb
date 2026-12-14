# frozen_string_literal: true

module Community
  module KiboUiDropzone
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(name: "photos[]", accept: { "image/*" => [] }, max_files: 10, min_size: 1024,
                         max_size: 10 * 1024 * 1024)
      end

      def sizes = render_component(name: "file", min_size: 1024, max_size: 10 * 1024 * 1024)
      def image_preview = render_component(name: "cover", accept: { "image/*" => [ ".png", ".jpg", ".jpeg" ] }, preview: true)
      def disabled = render_component(name: "file", disabled: true)
    end
  end
end
