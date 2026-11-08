# frozen_string_literal: true

module Community
  module SupabaseDropzoneNextjs
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(upload_url: "/uploads", max_files: 2, max_file_size: 10_000_000,
                         allowed_mime_types: [ "image/*" ])
      end

      def single = render_component(upload_url: "/uploads")
      def uploaded = render_component(uploaded: 2)
    end
  end
end
