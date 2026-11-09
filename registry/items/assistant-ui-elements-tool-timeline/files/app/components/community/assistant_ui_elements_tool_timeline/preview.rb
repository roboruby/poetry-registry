# frozen_string_literal: true

module Community
  module AssistantUiElementsToolTimeline
    class Preview < Poetry::Core::Preview::Base
      STEPS = [
        { id: "s1", verb: "Searched", chip: "retry_on", icon: "search" },
        { id: "s2", verb: "Read", chip: "app/jobs/sync_inventory_job.rb", icon: "file-text" },
        { id: "s3", verb: "Edited", chip: "app/jobs/sync_inventory_job.rb", icon: "pencil" },
        { id: "s4", verb: "Ran", chip: "bin/rails test test/jobs", icon: "terminal" }
      ].freeze

      def default
        render_component(steps: STEPS, visible_steps: 4, open: true, active_label: "Working", resting_label: "Edited 2 files",
                         stats: [ { file: "sync_inventory_job.rb", added: 12, removed: 3 } ])
      end

      def streaming
        render_component(steps: STEPS, visible_steps: 3, streaming: true, open: true, active_label: "Working", resting_label: "Worked for 18s")
      end
    end
  end
end
