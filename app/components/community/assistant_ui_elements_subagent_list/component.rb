# frozen_string_literal: true

module Community
  module AssistantUiElementsSubagentList
    # A card per subagent with its model and a thin progress bar: a spinner
    # while it runs, a check once done, and an optional summary card with an
    # indeterminate sweeping bar. The host re-renders it by its id: as agents
    # finish.
    #
    # Adapted from @assistant-ui/elements-subagent-list (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_subagent_list(agents: [{ name: "Search", model: "haiku" }], completed_count: 0, progress: [40], id: "subagents_1") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_subagent_list

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "agents: and summary_agent: are hashes {name:, model:}; progress: is one 0..100 number per agent (a missing entry is 0).",
        "The first completed_count agents render done; re-render the list by its id: as agents finish."
      ].freeze

      option :agents, ActiveModel::Type::Value.new, default: [], doc: "Subagents {name:, model:}, in order."
      option :completed_count, :integer, default: 0, doc: "How many of the first agents are done."
      option :progress, ActiveModel::Type::Value.new, default: [], doc: "Progress 0..100 per agent, by index."
      option :show_summary, :boolean, default: false, doc: "Show the summary card (needs summary_agent:)."
      option :summary_agent, ActiveModel::Type::Value.new, default: nil, doc: "The summary agent {name:, model:}."
      option :id, :string, default: nil, doc: "DOM id of the root."

      part "assistant-ui-elements-subagent-list", "The list root"
      part "assistant-ui-elements-subagent-list-agent", "One agent card (data-state done or running)"
      part "assistant-ui-elements-subagent-list-status-icon", "The check or spinner"
      part "assistant-ui-elements-subagent-list-name", "The agent name"
      part "assistant-ui-elements-subagent-list-model", "The model label"
      part "assistant-ui-elements-subagent-list-progress", "The progress track"
      part "assistant-ui-elements-subagent-list-progress-fill", "The progress fill"
      part "assistant-ui-elements-subagent-list-summary", "The summary card"

      def rows
        Array(agents).each_with_index.map do |agent, index|
          agent = agent.to_h.symbolize_keys
          share = RANGE.pct((Array(progress)[index] || 0), 100)
          { name: agent[:name], model: agent[:model], done: index < completed_count.to_i,
            share: share, now: js_number(share) }
        end
      end

      def summary
        show_summary && summary_agent.present? ? summary_agent.to_h.symbolize_keys : nil
      end

      private

      # A number as JavaScript prints it: 62.0 is 62, 33.33 stays.
      def js_number(value) = (value % 1).zero? ? value.to_i : value

      def paper = SURFACES::PAPER
      def mono = SURFACES::MONO
    end
  end
end
