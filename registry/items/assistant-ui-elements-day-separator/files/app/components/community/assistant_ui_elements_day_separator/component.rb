# frozen_string_literal: true

module Community
  module AssistantUiElementsDaySeparator
    # A short thread where a day rule (a hairline, the day, a hairline) sits
    # before each message whose day differs from the one before. User messages
    # are right-aligned bubbles, assistant messages plain text, and each
    # message's time shows only while its row is hovered.
    #
    # Adapted from @assistant-ui/elements-day-separator (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_day_separator(messages: [{ id: "1", day: "Today", time: "08:05", role: "user", text: "Hi" }]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_day_separator

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "messages: are hashes {id:, day:, time:, role:, text:}; role is the string user or assistant.",
        "A day rule renders before a message only when its day differs from the previous message's day.",
        "Each row's DOM id is message_<id>."
      ].freeze

      option :messages, ActiveModel::Type::Value.new, default: [], doc: "Dated messages {id:, day:, time:, role:, text:}, in order."

      part "assistant-ui-elements-day-separator", "The thread root"
      part "assistant-ui-elements-day-separator-day", "A day rule"
      part "assistant-ui-elements-day-separator-message", "A message row",
           states: { "data-role" => { condition: "the message's role", values: %w[user assistant] } }
      part "assistant-ui-elements-day-separator-text", "The message text"
      part "assistant-ui-elements-day-separator-time", "The message time"

      # Each message with whether it opens a new day.
      def rows
        last_day = nil
        Array(messages).map do |message|
          m = message.to_h.symbolize_keys
          new_day = m[:day] != last_day
          last_day = m[:day]
          m.merge(new_day: new_day, user: m[:role].to_s == "user")
        end
      end

      private

      def mono_class = SURFACES::MONO
    end
  end
end
