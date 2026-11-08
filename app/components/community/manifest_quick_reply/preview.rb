# frozen_string_literal: true

module Community
  module ManifestQuickReply
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def with_icons
        render_component(replies: [ { label: "Track order", icon: "package" }, { label: "Talk to a person", icon: "message-square" } ])
      end
    end
  end
end
