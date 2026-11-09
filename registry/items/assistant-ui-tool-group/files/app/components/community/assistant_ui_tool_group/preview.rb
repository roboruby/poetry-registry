# frozen_string_literal: true

module Community
  module AssistantUiToolGroup
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(count: 2, variant: :outline, open: true) { "Two tool calls go here." }
      end
    end
  end
end
