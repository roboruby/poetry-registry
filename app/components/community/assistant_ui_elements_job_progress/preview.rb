# frozen_string_literal: true

module Community
  module AssistantUiElementsJobProgress
    class Preview < Poetry::Core::Preview::Base
      STAGES = [
        { name: "fetch", weight: 1, description: "Downloading 1,284 rows from the warehouse" },
        { name: "clean", weight: 2, description: "Dropping duplicates and filling gaps" },
        { name: "embed", weight: 4, description: "Embedding rows in batches of 64" },
        { name: "index", weight: 1 }
      ].freeze

      def running
        render_component(title: "Index the support archive", stages: STAGES, stage_index: 2, stage_progress: 0.4,
                         eta: "~2m left", cancel_url: "/jobs/9/cancel")
      end

      def success
        render_component(title: "Index the support archive", stages: STAGES, stage_index: 4, stage_progress: 0, eta: "~2m left",
                         outcome: { status: "success", summary: "Indexed 1,284 rows." }, elapsed_ms: 222_000)
      end

      def failed
        render_component(title: "Index the support archive", stages: STAGES, stage_index: 2, stage_progress: 0.1, eta: "~2m left",
                         outcome: { status: "failed", summary: "The embedding service returned 503." }, elapsed_ms: 61_000)
      end
    end
  end
end
