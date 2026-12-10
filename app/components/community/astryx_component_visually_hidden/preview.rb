# frozen_string_literal: true

module Community
  module AstryxComponentVisuallyHidden
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Delete incident" }
      def block = render_component(as: :div) { "Actions available: Download, Share, Delete." }
    end
  end
end
