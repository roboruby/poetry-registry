# frozen_string_literal: true

module Community
  module AssistantUiElementsContextBreakdown
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          segments: [
            { label: "System", tokens: 3_200 },
            { label: "Tools", tokens: 12_400 },
            { label: "Messages", tokens: 48_900 },
            { label: "Files", tokens: 20_100 }
          ],
          limit: 200_000
        )
      end
    end
  end
end
