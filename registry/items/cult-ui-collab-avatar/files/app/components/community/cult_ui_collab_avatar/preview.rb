# frozen_string_literal: true

module Community
  module CultUiCollabAvatar
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(name: "Jordan Gilliam", color: "#0070F3", size: 32)
      end
    end
  end
end
