# frozen_string_literal: true

module Community
  module AssistantUiElementsTaskCard
    class Preview < Poetry::Core::Preview::Base
      def working
        render_component(label: "Audit the billing module", meta: "explorer", state: "working", elapsed: "4.2s") do
          tag.p("Reading app/models/invoice.rb", class: "text-xs text-muted-foreground")
        end
      end

      def done_open
        render_component(label: "Find flaky specs", state: "done", elapsed: "2m 5s", open: true) do |card|
          card.with_result { "Two specs depend on wall-clock time." }
          tag.p("Ran the suite 20 times", class: "text-xs text-muted-foreground")
        end
      end

      def cancelled
        render_component(label: "Draft the release notes", state: "cancelled")
      end
    end
  end
end
