# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageBranches
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(variants: [ "Lisbon's tram 28 climbs through Graca and Alfama.", "Take tram 28 from Martim Moniz, before nine.", "Skip tram 28 at midday; the 12E is quieter." ], index: 1)
      end

      def single
        render_component(variants: [ "Only one response so far." ])
      end
    end
  end
end
