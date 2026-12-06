# frozen_string_literal: true

module Community
  module ToolUiPlan
    # A step-by-step plan an assistant is working through: a card with the
    # plan's title and description, an "n of m complete" count over a
    # progress bar, and a list of todos joined by a connector line, each
    # marked pending, in progress (a spinner and a shimmering label),
    # completed or cancelled. A todo with a description discloses it on
    # press; todos past max_visible_todos: fold under an "n more" toggle.
    # When every todo is complete the bar turns success-green, glows once
    # and a check shows by the title. compact: true drops the header, the
    # count and the bar.
    #
    # Adapted from tool-ui's plan (MIT, Copyright (c) 2026 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A plan an agent streams
    #   <%= tool_ui_plan(id: "plan-1", title: "Ship the release", todos: [
    #         { id: "tests", label: "Run the tests", status: "completed" },
    #         { id: "notes", label: "Write the notes", status: "in_progress", description: "From the merged PRs." }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_plan

      STATUSES = %w[pending in_progress completed cancelled].freeze

      AGENT_RULES = [
        "todos: is an array of hashes with id:, label:, status: (pending, in_progress, completed or cancelled) and an optional description:.",
        "Re-render the plan with new statuses as the work moves; the server renders the finished state."
      ].freeze

      option :id, :string, doc: "A stable id for the payload, stamped as data-tool-ui-id."
      option :title, :string, required: true, doc: "The plan's heading."
      option :description, :string, doc: "A muted line under the title."
      option :todos, ActiveModel::Type::Value.new, required: true,
                     doc: "The steps: an array of hashes with id:, label:, status: and an optional description:."
      option :max_visible_todos, :integer, default: 4, doc: "How many todos show before the rest fold under \"n more\"."
      option :compact, :boolean, default: false, doc: "Drops the header, the count and the progress bar."

      validates :max_visible_todos, numericality: { greater_than_or_equal_to: 1 }
      validate :statuses_known

      part "tool-ui-plan", "The root holding the card"
      part "tool-ui-plan-progress", "The progress bar under the count", states: { "data-complete" => "every todo is completed" }
      part "tool-ui-plan-todo", "One todo row", states: { "data-status" => "pending, in_progress, completed or cancelled" }
      part "tool-ui-plan-more", "The \"n more\" disclosure holding the folded todos"

      def root_attributes
        super({ "data-tool-ui-id" => id.presence })
      end

      private

      def items
        @items ||= Array(todos).map do |todo|
          todo = todo.to_h.transform_keys(&:to_sym)
          { id: todo[:id].to_s, label: todo[:label].to_s, status: todo[:status].to_s, description: todo[:description].presence }
        end
      end

      def visible_todos = items.first(max_visible_todos)

      def hidden_todos = items.drop(max_visible_todos)

      def more_trigger_id = @more_trigger_id ||= "#{poetry_instance_id("tool-ui-plan")}-more"

      def completed_count = items.count { _1[:status] == "completed" }

      def all_complete? = items.any? && completed_count == items.size

      def progress = items.empty? ? 0 : (completed_count * 100.0 / items.size).round

      def label_class(status)
        css(status == "in_progress" ? :label_active : :label)
      end

      def statuses_known
        unknown = items.map { _1[:status] } - STATUSES
        errors.add(:todos, "has unknown statuses: #{unknown.uniq.join(", ")}") if unknown.any?
      end
    end
  end
end
