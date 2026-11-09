# frozen_string_literal: true

module Community
  module AssistantUiElementsToolGroup
    # Calls that went out together, collapsed to one row: a chevron, a label,
    # a summary (done/total while running, "n failed", else "n done") and a
    # status icon, over a list of the calls with their state, name, target and
    # duration. With toggle: true the header opens and closes the list in the
    # browser; open: is the starting state. The host re-renders the group by
    # its id as the calls change state.
    #
    # Adapted from @assistant-ui/elements-tool-group (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # Composes assistant-ui-elements-surfaces for the paper and mono classes.
    #
    # @example
    #   <%= assistant_ui_elements_tool_group(label: "Checked the deploy", tools: tools, open: false) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_tool_group

      CONTROLLER = :"community--assistant-ui-elements-tool-group"
      STATES = %w[running done failed].freeze

      AGENT_RULES = [
        "tools: is [{id:, name:, target:, state:, duration_ms:}], state \"running\" | \"done\" | \"failed\"; duration_ms may be nil.",
        "toggle: true (the original's onOpenChange given) makes the header a button the browser toggles and dispatches " \
        "community--assistant-ui-elements-tool-group:toggle { open }; toggle: false renders a plain header and the list only when open.",
        "Re-render the group by its id as calls change state."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :label, :string, required: true, doc: "The group's heading."
      option :tools, ActiveModel::Type::Value.new, default: [], doc: "The calls, hashes {id:, name:, target:, state:, duration_ms:}."
      option :open, :boolean, default: false, doc: "The list starts open."
      option :toggle, :boolean, default: true, doc: "The header opens and closes the list in the browser."
      option :id, :string, doc: "The root DOM id, for a Turbo Stream to target."

      part "assistant-ui-elements-tool-group", "The root", states: { "data-open" => { condition: "always", values: %w[true false] } }
      part "assistant-ui-elements-tool-group-header", "The header (a button when toggle)"
      part "assistant-ui-elements-tool-group-chevron", "The chevron"
      part "assistant-ui-elements-tool-group-label", "The label"
      part "assistant-ui-elements-tool-group-summary", "The summary count"
      part "assistant-ui-elements-tool-group-status", "A call's status cell"
      part "assistant-ui-elements-tool-group-list", "The list of calls"
      part "assistant-ui-elements-tool-group-tool", "One call", states: { "data-state" => "running, done or failed" }
      part "assistant-ui-elements-tool-group-name", "A call's tool name"
      part "assistant-ui-elements-tool-group-target", "A call's target"
      part "assistant-ui-elements-tool-group-duration", "A call's duration"

      def root_attributes
        attrs = { "data-open" => open.to_s }
        attrs[:id] = id if id.present?
        super(attrs)
      end

      private

      def calls = @calls ||= Array(tools).map { |tool| tool.to_h.with_indifferent_access }

      def running_count = calls.count { |tool| tool[:state].to_s == "running" }

      def failed_count = calls.count { |tool| tool[:state].to_s == "failed" }

      def group_state
        return :running if running_count.positive?

        failed_count.positive? ? :failed : :done
      end

      def summary
        case group_state
        when :running then "#{calls.size - running_count}/#{calls.size}"
        when :failed then "#{failed_count} failed"
        else "#{calls.size} done"
        end
      end

      def list_id = @list_id ||= (id.present? ? "#{id}_tools" : poetry_instance_id("tool-group-tools"))

      def show_list? = toggle || open

      def header_attributes
        attrs = { class: class_names(css(:header), (css(:header_toggle) if toggle)), data: { slot: "assistant-ui-elements-tool-group-header" } }
        return attrs unless toggle

        attrs.merge(type: "button", "aria-expanded": open.to_s, "aria-controls": list_id,
                    data: attrs[:data].merge(action: "click->#{CONTROLLER}#toggle", "#{CONTROLLER.to_s.tr("-", "_")}_target": "header"))
      end

      def status_icon(state, classes)
        name = { "running" => :"loader-circle", "failed" => :x }.fetch(state.to_s, :check)
        render(Poetry::Ui::Icon::Component.new(name: name, class: classes, "aria-hidden": "true"))
      end

      def group_icon
        classes = { running: css(:spinner), failed: css(:failed_icon), done: css(:done_icon) }.fetch(group_state)
        status_icon(group_state, classes)
      end

      def tool_icon(state)
        classes = { "running" => css(:tool_spinner), "failed" => css(:tool_failed) }.fetch(state.to_s, css(:tool_done))
        status_icon(state, classes)
      end
    end
  end
end
