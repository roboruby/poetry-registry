# frozen_string_literal: true

module Community
  module ManifestPostDetail
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def pip = render_component(display_mode: :pip)
      def fullscreen = render_component(display_mode: :fullscreen)
    end
  end
end
