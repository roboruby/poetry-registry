# frozen_string_literal: true

module Community
  module AssistantUiDirectiveText
    # The text message part that shows `:type[label]{name=id}` directives as
    # inline chips: a thin adapter over the directive text base, which parses
    # and draws the chips. It takes a text part hash
    # `{ id:, type: "text", text:, status: }` (symbol or string keys). With an
    # id the root is "part_<id>", so a Turbo Stream can replace it as the
    # server flips its data-status. The root is a paragraph-like block that
    # keeps the text's line breaks.
    #
    # The syntax is assistant-ui's default formatter's. A custom formatter is
    # a host concern: the host passes text already written in this syntax.
    #
    # Adapted from assistant-ui's directive-text (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A user message with two mentions
    #   <%= assistant_ui_directive_text(part: { id: "p1", type: "text", text: "Read :file[README.md] with :tool[grep]" }, icons: { "file" => "file-text" }, fallback_icon: "wrench") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_directive_text

      AGENT_RULES = [
        "part: is a text part hash {id:, type: \"text\", text:, status:}, symbol or string keys; " \
        "icons: maps a directive type to a lucide icon name and fallback_icon: names the icon for any other type."
      ].freeze

      option :part, ActiveModel::Type::Value.new, required: true, doc: "The text part, a hash with symbol or string keys."
      option :icons, ActiveModel::Type::Value.new, default: {}, doc: "Maps a directive type to a lucide icon name."
      option :fallback_icon, :string, doc: "The lucide icon name for a type icons: does not list."

      part "assistant-ui-directive-text", "The text part root; \"part_<id>\" when the part has an id",
           states: { "data-status" => { condition: "the part's status", values: %w[running complete error] } }

      def root_attributes
        attrs = { "data-status" => status }
        attrs["id"] = "part_#{text_part[:id]}" if text_part[:id].present?
        super(attrs)
      end

      private

      def text_part = @text_part ||= part.to_h.with_indifferent_access

      def status = text_part[:status].presence&.to_s || "complete"
    end
  end
end
