# frozen_string_literal: true

module Community
  module CultUiIllustrationCommentBubble
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(user: "Jane") do
          "Can we ship this behind beta first?"
        end
      end
    end
  end
end
