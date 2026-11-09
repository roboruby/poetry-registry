# frozen_string_literal: true

module Community
  module AssistantUiContextDisplay
    # The context-window meter wired to a thread: give it the thread's
    # messages and it reads the token usage the newest assistant message
    # reports, then draws the ring, bar or text meter of
    # Community::AssistantUiElementsContextDisplay. A usage: hash passed
    # directly wins over the messages.
    #
    # Adapted from assistant-ui's context-display (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui. The
    # usage extraction of @assistant-ui/ai-sdk's useThreadTokenUsage is
    # ported inline as private Ruby.
    #
    # @example From the thread's messages
    #   <%= assistant_ui_context_display(model_context_window: 200_000, messages: @messages, variant: :bar) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_context_display

      USAGE_KEYS = %i[input_tokens output_tokens reasoning_tokens cached_input_tokens total_tokens].freeze

      AGENT_RULES = [
        "usage: wins; otherwise the newest assistant message in messages: whose metadata carries usage (metadata[:usage], then metadata[:custom][:usage], then the sum of metadata[:steps][i][:usage]) is read.",
        "Nothing renders when no usage is found."
      ].freeze

      option :model_context_window, :integer, required: true, doc: "The model's context window, in tokens."
      option :usage, ActiveModel::Type::Value.new, doc: "Token usage hash; wins over messages."
      option :messages, ActiveModel::Type::Value.new, doc: "The thread's messages, oldest first, each { role:, metadata: }."
      option :variant, :symbol, default: :ring, doc: "The preset: ring, bar or text."
      option :side, :symbol, default: :top, doc: "Where the tooltip opens: top, right, bottom or left."

      part "assistant-ui-context-display", "Documents the wrapper; the meter is the base component's own markup"

      # @api private
      def call
        render Community::AssistantUiElementsContextDisplay::Component.new(
          variant:, model_context_window:, usage: resolved_usage, side:
        )
      end

      private

      def resolved_usage
        return usage unless usage.nil?
        Array(messages).reverse_each do |message|
          found = message_usage(message)
          return found if found
        end
        nil
      end

      def message_usage(message)
        message = deep_symbolize(message)
        return unless message.is_a?(Hash) && message[:role].to_s == "assistant"
        metadata = message[:metadata]
        return unless metadata.is_a?(Hash)

        top = normalize(metadata[:usage])
        return with_total(top) if top
        custom = metadata[:custom].is_a?(Hash) ? normalize(metadata[:custom][:usage]) : nil
        return with_total(custom) if custom
        steps_usage(metadata[:steps])
      end

      def steps_usage(steps)
        return unless steps.is_a?(Array)
        sums = Hash.new(0)
        present = {}
        with_usage = computable = 0
        steps.each do |step|
          u = step.is_a?(Hash) ? normalize(step[:usage]) : nil
          next unless u
          with_usage += 1
          if (t = total_of(u))
            sums[:total_tokens] += t
            computable += 1
          end
          (USAGE_KEYS - [ :total_tokens ]).each do |key|
            next unless u.key?(key)
            sums[key] += u[key]
            present[key] = true
          end
        end
        return if with_usage.zero?
        result = {}
        result[:total_tokens] = sums[:total_tokens] if computable == with_usage
        (USAGE_KEYS - [ :total_tokens ]).each { |key| result[key] = sums[key] if present[key] }
        result
      end

      def normalize(value)
        return unless value.is_a?(Hash)
        result = {}
        USAGE_KEYS.each do |key|
          count = token_count(value[key])
          result[key] = count unless count.nil?
        end
        if !result.key?(:reasoning_tokens) && value[:output_token_details].is_a?(Hash)
          count = token_count(value[:output_token_details][:reasoning_tokens])
          result[:reasoning_tokens] = count unless count.nil?
        end
        if !result.key?(:cached_input_tokens) && value[:input_token_details].is_a?(Hash)
          count = token_count(value[:input_token_details][:cache_read_tokens])
          result[:cached_input_tokens] = count unless count.nil?
        end
        result.empty? ? nil : result
      end

      def token_count(value)
        return unless value.is_a?(Numeric) && !(value.respond_to?(:finite?) && !value.finite?) && value >= 0
        value
      end

      def total_of(u)
        return u[:total_tokens] if u.key?(:total_tokens)
        u[:input_tokens] + u[:output_tokens] if u.key?(:input_tokens) && u.key?(:output_tokens)
      end

      def with_total(u)
        total = total_of(u)
        total.nil? ? u : u.merge(total_tokens: total)
      end

      def deep_symbolize(value)
        case value
        when Hash then value.to_h { |k, v| [ k.respond_to?(:to_sym) ? k.to_sym : k, deep_symbolize(v) ] }
        when Array then value.map { |v| deep_symbolize(v) }
        else value
        end
      end
    end
  end
end
