# frozen_string_literal: true

module Community
  module AssistantUiMessageTiming
    # A reply's streaming stats as a small badge: the total time on a
    # monospace button, and a tooltip on hover and keyboard focus with the
    # first token, total, speed and chunk count. Renders nothing when the
    # timing has no total_stream_time. Meant for a message's action bar,
    # beside copy and reload.
    #
    # Adapted from assistant-ui's message-timing (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example In an action bar
    #   <%= assistant_ui_message_timing(timing: message.dig(:metadata, :timing)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_message_timing

      SIDES = %i[top right bottom left].freeze

      AGENT_RULES = [
        "timing: is {first_token_time:, total_stream_time:, tokens_per_second:, total_chunks:} (ms, ms, float, integer); string keys work. " \
        "Without total_stream_time nothing renders.",
        "First token and Speed rows show only when their values are present."
      ].freeze

      option :timing, ActiveModel::Type::Value.new, doc: "The message's timing hash: first_token_time, total_stream_time (ms), tokens_per_second, total_chunks."
      option :side, :symbol, default: :right, doc: "Where the tooltip opens: top, right, bottom or left."
      option :open, :boolean, default: false, doc: "Server-renders the tooltip open."

      validates :side, inclusion: { in: SIDES }

      part "assistant-ui-message-timing", "The tooltip's root around the badge and its bubble, with no box of its own"
      part "message-timing-popover", "The tooltip bubble with the rows"

      # Nothing to show until the stream has a total.
      def render?
        data[:total_stream_time] != nil
      end

      # @api private
      def call
        render(Poetry::Ui::Tooltip::Component.new(**tooltip_options)) do |tip|
          tip.with_trigger(compose: true) do |wiring|
            content_tag(:button, format_ms(data[:total_stream_time]), **trigger_attributes(wiring))
          end
          rows_html
        end
      end

      private

      def data = @data ||= timing.to_h.with_indifferent_access

      def tooltip_options
        options = { side:, side_offset: 8, open:, delay_duration: 0, identity: self.class.component_title,
                    content_class: css(:popover), class: css(:tooltip), data: { slot: root_slot } }
        stable_key ? options.merge(key: stable_key) : options
      end

      def trigger_attributes(wiring)
        own = { type: "button", "aria-label": "Message timing", class: css(:trigger) }
        Poetry::Core::HTML::Attributes.merged(own, wiring).symbolize_keys
      end

      def rows
        list = []
        list << [ "First token", format_ms(data[:first_token_time]) ] unless data[:first_token_time].nil?
        list << [ "Total", format_ms(data[:total_stream_time]) ]
        list << [ "Speed", "#{format('%.1f', data[:tokens_per_second].to_f)} tok/s" ] unless data[:tokens_per_second].nil?
        list << [ "Chunks", data[:total_chunks].to_s ]
        list
      end

      def rows_html
        content_tag(:div, class: css(:grid), data: { slot: "message-timing-popover" }) do
          safe_join(rows.map do |label, value|
            content_tag(:div, class: css(:row)) do
              content_tag(:span, label, class: css(:label)) + content_tag(:span, value, class: css(:value))
            end
          end)
        end
      end

      # formatTimingMs: under a second whole milliseconds, else seconds to two places.
      def format_ms(ms)
        return "—" if ms.nil?
        return "#{ms.to_f.round}ms" if ms.to_f < 1000

        "#{format('%.2f', ms.to_f / 1000)}s"
      end
    end
  end
end
