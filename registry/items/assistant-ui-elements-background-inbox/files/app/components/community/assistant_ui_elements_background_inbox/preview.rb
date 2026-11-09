# frozen_string_literal: true

module Community
  module AssistantUiElementsBackgroundInbox
    class Preview < Poetry::Core::Preview::Base
      RUNS = [
        { id: "r1", title: "Summarize the Q3 report", state: "ready", elapsed: "2:14", summary: "12 pages, 4 findings" },
        { id: "r2", title: "Crawl the docs site", state: "running", elapsed: "0:48" },
        { id: "r3", title: "Export the invoices", state: "failed", elapsed: "0:09", summary: "Permission denied" }
      ].freeze

      def with_collect
        render_component(runs: RUNS, collect_url: "/runs/:id/collect")
      end

      def read_only
        render_component(runs: RUNS)
      end
    end
  end
end
