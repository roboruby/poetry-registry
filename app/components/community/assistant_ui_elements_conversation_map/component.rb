# frozen_string_literal: true

module Community
  module AssistantUiElementsConversationMap
    # A thin rail of ticks beside a thread, one per turn: the active turn's
    # tick is heavier, the turns in view are mid-weight, the rest are faint.
    # Pointing at the rail grows the ticks out by tier; hovering or
    # keyboard-focusing a tick opens a small card with that turn's title and
    # preview. A click scrolls the turn's message root (DOM id
    # "message_<id>") into view and dispatches
    # community--assistant-ui-elements-conversation-map:select with the id.
    # Arrow Up/Down, Home and End move between ticks (one tab stop).
    #
    # Adapted from @assistant-ui/elements-conversation-map (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example Beside a thread column
    #   <%= assistant_ui_elements_conversation_map(entries: turns, active_id: "m4", visible_ids: %w[m3 m5]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_conversation_map

      SIDES = %i[right left].freeze
      TICK_SLOT = "assistant-ui-elements-conversation-map-tick"
      CARD_SLOT = "assistant-ui-elements-conversation-map-card"

      AGENT_RULES = [
        "entries: is [{id:, title:, preview:}] in thread order; a tick's click scrolls #message_<id> into view.",
        "active_id: and visible_ids: are the host's view of the thread; update them with a Turbo Stream or morph."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-conversation-map" do
            register
            action :keydown, on: :keydown
            action :focus_in, on: :focusin
            action :focus_out, on: :focusout
            action :select, on: :click
          end
        end
      end

      option :entries, ActiveModel::Type::Value.new, default: [], doc: "The turns, in order: [{id:, title:, preview:}]."
      option :active_id, :string, doc: "The id of the turn the reader is on."
      option :visible_ids, ActiveModel::Type::Value.new, default: [], doc: "The ids of the turns on screen."
      option :side, :symbol, default: :right, doc: "Where the card opens: right or left."

      validates :side, inclusion: { in: SIDES }

      part "assistant-ui-elements-conversation-map", "The nav rail holding the ticks"
      part "assistant-ui-elements-conversation-map-tick", "One turn's button, with its bar inside",
           states: { "data-active" => "the active turn", "data-in-view" => "the active turn or one on screen" }
      part "assistant-ui-elements-conversation-map-card", "The hover card's title and preview"

      private

      def rows
        @rows ||= Array(entries).map { |entry| entry.to_h.with_indifferent_access }
      end

      def active_index = rows.index { |entry| entry[:id].to_s == active_id.to_s }

      def in_view = @in_view ||= Array(visible_ids).map(&:to_s)

      def tabbable_index
        Community::AssistantUiElementsRangeHelper.clamp(active_index || 0, 0, [ rows.length - 1, 0 ].max)
      end

      def nav_attributes
        root_attributes("data-slot" => root_slot, "aria-label" => "Conversation map")
      end

      def card(entry, index, &)
        options = { side:, side_offset: 10, open_delay: 120, close_delay: 80,
                    content_class: css(:card), class: css(:tick_box) }
        options[:key] = "#{stable_key}-#{entry[:id]}" if stable_key
        render(Poetry::Ui::HoverCard::Component.new(**options), &)
      end

      def anchor_attributes(wiring)
        Poetry::Core::HTML::Attributes.merged({ class: css(:anchor) }, wiring).symbolize_keys
      end

      def tick(entry, index, current, on_screen)
        element_tag(:button, element_tag(:span, "", class: bar_class(current, on_screen)),
                    type: "button", class: css(:tick), "aria-label": entry[:title],
                    "aria-current": (current ? "true" : nil), tabindex: (index == tabbable_index ? 0 : -1),
                    data: { slot: TICK_SLOT, active: (current ? "" : nil), in_view: (on_screen ? "" : nil),
                            entry_id: entry[:id] })
      end

      def bar_class(current, on_screen)
        return class_names(css(:bar), css(:bar_active)) if current

        class_names(css(:bar), css(:bar_idle), on_screen ? css(:bar_in_view) : css(:bar_rest))
      end
    end
  end
end
