# frozen_string_literal: true

module Community
  module AssistantUiElementsScrollAnchor
    # Streaming never steals the reader's scroll position: a paper panel of
    # chat rows where the first three show, the rest arrive one at a time,
    # and once the reader has looked away a floating "N new messages" pill
    # offers the way back down (by click, or by itself after a while).
    #
    # The server renders every row; rows past the first three carry
    # data-state="pending" and stay hidden until the controller reveals them
    # on the original's timeline (one every 1300 ms; unpinned at the fourth;
    # the pill jumps on click or 2400 ms after two or more unseen). When every
    # row shows and the view is pinned it dispatches
    # community--assistant-ui-elements-scroll-anchor:settled. paused: true
    # holds the first three. Under reduced motion every row shows at once.
    #
    # Adapted from @assistant-ui/elements-scroll-anchor (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # Composes assistant-ui-elements-surfaces for the paper, field and
    # floating classes.
    #
    # @example
    #   <%= assistant_ui_elements_scroll_anchor(id: "anchor_1", messages: [{ role: "user", text: "Why is it slow?" }, { role: "assistant", text: "No index." }]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_scroll_anchor

      CONTROLLER = :"community--assistant-ui-elements-scroll-anchor"
      ROLES = %w[user assistant].freeze
      INITIAL_COUNT = 3

      AGENT_RULES = [
        "messages: are hashes {role: \"user\" | \"assistant\", text:}; with id: each row's DOM id is <id>_message_<index>.",
        "The server renders every row; the controller reveals rows past the first three in the browser and dispatches " \
        "community--assistant-ui-elements-scroll-anchor:settled when all show and the view is pinned. paused: true holds the first three."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :paused, from: :paused
          end
        end
        on :jump do
          controller(CONTROLLER) { action :jump, on: "click" }
        end
      end

      option :messages, ActiveModel::Type::Value.new, default: [], doc: "The rows, each {role: \"user\" | \"assistant\", text:}."
      option :paused, :boolean, default: false, doc: "Holds the first three rows; nothing more arrives."
      option :id, :string, default: nil, doc: "The root's DOM id; rows take <id>_message_<index>."

      part "assistant-ui-elements-scroll-anchor", "The paper panel",
           states: { "data-paused" => { condition: "always", values: %w[true false] },
                     "data-pinned" => { condition: "always", values: %w[true false] } }
      part "assistant-ui-elements-scroll-anchor-viewport", "The column of rows (not reader-scrollable)"
      part "assistant-ui-elements-scroll-anchor-message", "One row",
           states: { "data-role" => { condition: "always", values: ROLES },
                     "data-state" => { condition: "always", values: %w[shown pending] } }
      part "assistant-ui-elements-scroll-anchor-fade", "The top fade"
      part "assistant-ui-elements-scroll-anchor-jump", "The new-messages pill, hidden while pinned"
      part "assistant-ui-elements-scroll-anchor-jump-count", "The pill's label"

      def root_attributes
        own = { "data-paused" => paused.to_s, "data-pinned" => "true" }
        own["id"] = id if id.present?
        super(own)
      end

      def rows
        Array(messages).map { |message| message.to_h.symbolize_keys }
      end

      def row_attributes(message, index)
        role = message[:role].to_s
        raise ArgumentError, "message role: must be one of #{ROLES.join(", ")}" unless ROLES.include?(role)

        attrs = { "data-role" => role, "data-state" => index < INITIAL_COUNT ? "shown" : "pending",
                  "class" => css(:"message_#{role}") }
        attrs["id"] = "#{id}_message_#{index}" if id.present?
        element_attributes(:message, attrs)
      end

      def jump_attributes
        element_attributes(:jump, { "type" => "button", "hidden" => true })
      end
    end
  end
end
