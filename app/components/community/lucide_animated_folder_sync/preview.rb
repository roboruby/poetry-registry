# frozen_string_literal: true

module Community
  module LucideAnimatedFolderSync
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def large_muted = render_component(size: 40, class: "text-muted-foreground")
    end
  end
end
