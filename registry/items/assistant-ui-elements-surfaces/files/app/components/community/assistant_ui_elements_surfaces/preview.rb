# frozen_string_literal: true

module Community
  module AssistantUiElementsSurfaces
    class Preview < Poetry::Core::Preview::Base
      def shimmer
        render_component(kind: :shimmer, text: "Thinking")
      end

      def shimmer_done
        render_component(kind: :shimmer, text: "Thought for 4s", active: false)
      end

      def swap
        render_component(kind: :swap, labels: %w[Copy Copied])
      end

      def swap_active
        render_component(kind: :swap, labels: %w[Copy Copied], active: 1)
      end
    end
  end
end
