# frozen_string_literal: true

module Community
  module AssistantUiReasoning
    # One reasoning group of an assistant message, wired to the message the
    # host owns: the reasoning panel (Community::AssistantUiElementsReasoning)
    # over the parts from start_index: to end_index:, each part's text drawn
    # as Markdown by Community::AssistantUiMarkdownText.
    #
    # The label shimmers only while the message is running AND some part in
    # the range is running: a part still marked "running" in a finished
    # message reads as settled. The panel's root is "part_<first id>" with
    # data-status, so a Turbo Stream replaces the group as tokens arrive.
    # While streaming, a running part's Markdown ends in the pulsing dot, as
    # the original's MarkdownText does; the part goes to the Markdown
    # without its id, so only the panel's root carries a part_ id.
    #
    # The message is a hash, symbol or string keys:
    #   { id:, role: "assistant", status: "running" | "complete" | ..., parts: [
    #     { id:, type: "reasoning", text:, status:, duration: }, ...] }
    #
    # A single reasoning part outside a group is assistant_ui_markdown_text
    # alone (the original's Reasoning is memo(MarkdownText)).
    #
    # Adapted from assistant-ui's reasoning (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example The reasoning group at the head of a message
    #   <%= assistant_ui_reasoning(message: message, start_index: 0, end_index: 1) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_reasoning

      CONTROLLER = :"community--assistant-ui-reasoning"

      AGENT_RULES = [
        "message: is {id:, role:, parts:, status:}, symbol or string keys; start_index:/end_index: bound the group " \
        "(inclusive, default every part); only parts with type \"reasoning\" in that range are drawn.",
        "Streaming is the message's status \"running\" and a part in the range with status \"running\"; the server flips both.",
        "variant: and open: pass through to the reasoning panel."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :lock, on: :click
          end
        end
      end

      option :message, ActiveModel::Type::Value.new, required: true, doc: "The assistant message, a hash with symbol or string keys."
      option :start_index, :integer, default: 0, doc: "The group's first part index in message parts (inclusive)."
      option :end_index, :integer, doc: "The group's last part index (inclusive); defaults to the last part."
      option :open, :boolean, default: false, doc: "The panel's resting state once streaming ends."
      option :variant, :string, default: "outline", doc: "outline, ghost or muted (the panel's variants)."

      part "assistant-ui-reasoning", "The group wrapper; holds the reasoning panel"
      part "assistant-ui-reasoning-text", "One part's Markdown inside the panel"

      private

      def source = @source ||= message.to_h.with_indifferent_access

      def all_parts = Array(source[:parts]).map { |part| part.to_h.with_indifferent_access }

      def group
        @group ||= begin
          last = end_index || (all_parts.size - 1)
          Array(all_parts[start_index..last]).select { _1[:type].to_s == "reasoning" }
        end
      end

      def streaming?
        source[:status].to_s == "running" && group.any? { _1[:status].to_s == "running" }
      end

      # The panel also shimmers for any part marked "running"; once the
      # message has finished, such a part is handed over as settled.
      def panel_parts
        return group if streaming?

        group.map { _1[:status].to_s == "running" ? _1.merge(status: "complete") : _1 }
      end

      # The part as the Markdown draws it: no id (the panel's root holds
      # the part_ id), and "running", for the dot, only while streaming.
      def text_part(part)
        { text: part[:text].to_s, status: (streaming? && part[:status].to_s == "running" ? "running" : nil) }
      end

      def panel
        Community::AssistantUiElementsReasoning::Component.new(
          parts: panel_parts, streaming: streaming?, open: open, variant: variant.to_sym
        )
      end
    end
  end
end
