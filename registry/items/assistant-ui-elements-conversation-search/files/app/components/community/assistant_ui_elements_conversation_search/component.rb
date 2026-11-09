# frozen_string_literal: true

module Community
  module AssistantUiElementsConversationSearch
    # A find-in-conversation pill: a search field (Enter submits the query to
    # the host), the match count, Previous and Next buttons, the active
    # match's snippet below and a rail of ticks beside it, one per match at
    # its position down the conversation. A hit is
    # {id:, before:, match:, after:, position:}. Previous and Next step in the
    # browser with wrap-around and dispatch
    # community--assistant-ui-elements-conversation-search:step with the hit
    # id, so the host can scroll to it.
    #
    # Adapted from @assistant-ui/elements-conversation-search (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_conversation_search(query: "deploy", hits: hits, active_index: 0, url: thread_search_path(thread)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_conversation_search

      SLOT = "assistant-ui-elements-conversation-search"
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "hits: is [{id:, before:, match:, after:, position:}], position the percent down the conversation.",
        "Enter submits a GET with q to url:; the host re-renders the hits."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-conversation-search" do
            register
            action :step, on: :click
          end
        end
      end

      option :query, :string, default: "", doc: "The search text the field shows."
      option :hits, ActiveModel::Type::Value.new, default: [], doc: "The matches: [{id:, before:, match:, after:, position:}]."
      option :active_index, :integer, default: 0, doc: "The match shown, clamped into range."
      option :url, :string, doc: "Where Enter in the field submits the query (GET, as q)."

      part "assistant-ui-elements-conversation-search", "The root"
      part "assistant-ui-elements-conversation-search-input", "The search field"
      part "assistant-ui-elements-conversation-search-count", "The match count"
      part "assistant-ui-elements-conversation-search-prev", "The Previous match button"
      part "assistant-ui-elements-conversation-search-next", "The Next match button"
      part "assistant-ui-elements-conversation-search-snippet", "One match's snippet",
           states: { "data-active" => "the shown snippet" }
      part "assistant-ui-elements-conversation-search-match", "The matched words"
      part "assistant-ui-elements-conversation-search-rail", "The rail of ticks"
      part "assistant-ui-elements-conversation-search-tick", "One match's tick",
           states: { "data-active" => "the active match" }

      private

      def rows
        @rows ||= Array(hits).map { |hit| hit.to_h.with_indifferent_access }
      end

      def index
        return -1 if rows.empty?

        Community::AssistantUiElementsRangeHelper.clamp(active_index.to_i, 0, rows.length - 1)
      end

      def count_text = rows.empty? ? "0" : "#{index + 1}/#{rows.length}"

      def root_tag_attributes
        root_attributes("data-slot" => root_slot)
      end

      def step_button(delta, label, icon)
        element_tag(:button, helpers.poetry_icon(name: icon, class: "size-3.5"),
                    type: "button", "aria-label": label, class: css(:step),
                    data: { slot: "#{SLOT}-#{delta.negative? ? 'prev' : 'next'}", delta: delta })
      end

      def tick_position(hit) = Community::AssistantUiElementsRangeHelper.clamp(hit[:position].to_f, 0, 100)
    end
  end
end
