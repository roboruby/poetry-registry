# frozen_string_literal: true

module Community
  module CultUiHaloDropzone
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(name: "files[]", multiple: true)

      def with_uploads
        render_component(name: "files[]", multiple: true, show_success_thumbnails: false) do |dropzone|
          dropzone.with_upload(name: "launch-plan.pdf", size: 1_887_437, progress: 100, done: true)
          dropzone.with_upload(name: "q3-forecast.xlsx", size: 88_064, progress: 64)
        end
      end

      def solid = render_component(name: "cover", translucent: false, format_hint: "")
      def closed = render_component(name: "archive", disabled: true, empty_label: "Uploads are closed")
    end
  end
end
