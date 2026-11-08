# frozen_string_literal: true

module Community
  module ToolUiPlan
    class Preview < Poetry::Core::Preview::Base
      TODOS = [
        { id: "audit", label: "Audit the current routes", status: "completed" },
        { id: "schema", label: "Draft the new schema", status: "completed", description: "Tables for accounts, plans and invoices." },
        { id: "migrate", label: "Write the migrations", status: "in_progress" },
        { id: "backfill", label: "Backfill existing customers", status: "pending" },
        { id: "legacy", label: "Remove the legacy billing job", status: "cancelled" }
      ].freeze

      def default
        render_component(id: "plan-preview", title: "Move billing to the new schema",
          description: "Five steps, run in order", todos: TODOS)
      end

      def compact
        render_component(id: "plan-preview-compact", title: "Move billing", todos: TODOS.first(3), compact: true)
      end
    end
  end
end
