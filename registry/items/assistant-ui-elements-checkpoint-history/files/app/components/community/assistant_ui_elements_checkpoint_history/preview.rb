# frozen_string_literal: true

module Community
  module AssistantUiElementsCheckpointHistory
    class Preview < Poetry::Core::Preview::Base
      CHECKPOINTS = [
        { id: "c1", label: "Scaffold the project", at: "9:02", files: 12 },
        { id: "c2", label: "Add the sign-in form", at: "9:20", files: 4 },
        { id: "c3", label: "Wire up the API", at: "9:41", files: 7 }
      ].freeze

      def default
        render_component(checkpoints: CHECKPOINTS, current_id: "c2", restore_url: "/checkpoints/:id/restore")
      end

      def read_only
        render_component(checkpoints: CHECKPOINTS, current_id: "c3")
      end
    end
  end
end
