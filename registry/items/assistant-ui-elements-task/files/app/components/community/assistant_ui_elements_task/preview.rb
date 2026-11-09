# frozen_string_literal: true

module Community
  module AssistantUiElementsTask
    class Preview < Poetry::Core::Preview::Base
      def completed
        render_component(timing: { started_at: 1_000, completed_at: 13_400 })
      end

      def running
        render_component(timing: { started_at: (Time.now.to_f * 1000).to_i - 5_000 }, running: true)
      end
    end
  end
end
