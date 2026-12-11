# frozen_string_literal: true

module Community
  module AstryxComponentChatToolCalls
    class Preview < Poetry::Core::Preview::Base
      EDITS = [
        { name: "read", target: "src/components/DataGrid.tsx", duration: "30ms" },
        { name: "edit", target: "src/components/DataGrid.tsx", duration: "85ms", additions: 24, deletions: 8 },
        { name: "edit", target: "src/components/DataGrid.test.tsx", duration: "60ms", additions: 45 }
      ].freeze

      STATUSES = [
        { name: "bash", target: "yarn build", status: :pending },
        { name: "bash", target: "yarn test", status: :running },
        { name: "edit", target: "src/App.tsx", duration: "120ms", additions: 8, deletions: 2 },
        { name: "bash", target: "yarn lint", status: :error, duration: "0.8s", error_message: "3 lint errors found" }
      ].freeze

      def single
        render_component(calls: [ { name: "bash", target: "git status", duration: "1.2s" } ])
      end

      def expanded
        render_component(expanded: true, calls: EDITS)
      end

      def collapsed
        render_component(calls: STATUSES)
      end

      def labelled
        render_component(expanded: true, label: "Updated the data grid", calls: EDITS)
      end

      def statuses
        render_component(expanded: true, calls: STATUSES)
      end
    end
  end
end
