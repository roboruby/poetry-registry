# frozen_string_literal: true

module Community
  module AssistantUiElementsTodoList
    # A titled checklist of an agent's steps with a done/total count, per-row
    # status markers, and an optional fold that hides pending rows past
    # max_visible behind a Show more / Show less button.
    #
    # Adapted from @assistant-ui/elements-todo-list (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_todo_list(items: [{ id: "t1", text: "Read the spec", status: "done" }], title: "Plan") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_todo_list

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper
      CONTROLLER = "community--assistant-ui-elements-todo-list"
      STATUSES = %w[pending active done failed cancelled].freeze

      AGENT_RULES = [
        "items: are hashes {id:, text:, status:, description:, reason:}; status is pending, active, done, failed or cancelled.",
        "max_visible: folds the rows past it (active and failed rows stay shown) behind a Show N more button the browser toggles.",
        "revision: appends \" · rev N\" to the count. Answer updates with a Turbo Stream replacing the root by id."
      ].freeze

      option :items, ActiveModel::Type::Value.new, default: [], doc: "Rows {id:, text:, status:, description:, reason:}."
      option :revision, ActiveModel::Type::Value.new, default: nil, doc: "A revision number shown after the count."
      option :title, :string, default: "Todos", doc: "The heading."
      option :description, :string, default: nil, doc: "A line under the heading."
      option :max_visible, ActiveModel::Type::Value.new, default: nil, doc: "Rows shown before the fold."
      option :id, :string, default: nil, doc: "The root's DOM id."

      part "assistant-ui-elements-todo-list", "The list root",
           states: { "data-expanded" => { condition: "when folding", values: %w[true false] } }
      part "assistant-ui-elements-todo-list-count", "The done/total count"
      part "assistant-ui-elements-todo-list-list", "The rows"
      part "assistant-ui-elements-todo-list-item", "One row (data-status)"
      part "assistant-ui-elements-todo-list-marker", "The status marker"
      part "assistant-ui-elements-todo-list-text", "The row text"
      part "assistant-ui-elements-todo-list-detail", "A description or failure reason"
      part "assistant-ui-elements-todo-list-toggle", "The Show more / Show less button"

      def root_attributes
        attrs = id.present? ? { id: id } : {}
        if can_fold?
          attrs.merge!("data-controller" => CONTROLLER, "data-expanded" => "false",
                       "data-action" => "turbo:morph-element->#{CONTROLLER}#morphed",
                       "data-#{CONTROLLER}-more-value" => folded_count.to_s)
        end
        super(**attrs)
      end

      def rows
        Array(items).map { |item| item.to_h.symbolize_keys }
      end

      def count_text
        done = rows.count { |row| row[:status].to_s == "done" }
        total = rows.count { |row| row[:status].to_s != "cancelled" }
        revision.nil? ? "#{done}/#{total}" : "#{done}/#{total} · rev #{revision}"
      end

      def visible_count = RANGE.clamp(max_visible || rows.length, 0, rows.length).floor

      def folded?(row, index)
        !max_visible.nil? && index >= visible_count && !%w[active failed].include?(row[:status].to_s)
      end

      def folded_count = rows.each_with_index.count { |row, index| folded?(row, index) }

      def can_fold? = folded_count.positive?

      def list_id = @list_id ||= (id.present? ? "#{id}_list" : poetry_instance_id("todo-list"))

      def surfaces_mono = SURFACES::MONO
      def ghost = SURFACES::GHOST_BUTTON

      def icon(name, classes)
        render(Poetry::Ui::Icon::Component.new(name: name, class: classes, "aria-hidden": "true"))
      end

      def text_class(status)
        case status
        when "done", "cancelled" then css(:text_muted_struck)
        when "active" then css(:text_active)
        when "pending" then css(:text_muted)
        when "failed" then css(:text_failed)
        end
      end
    end
  end
end
