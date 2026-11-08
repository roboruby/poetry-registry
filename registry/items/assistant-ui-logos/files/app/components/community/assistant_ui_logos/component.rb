# frozen_string_literal: true

module Community
  module AssistantUiLogos
    # The Claude, OpenAI and Gemini marks as inline SVG, chosen with
    # provider:. Size and colour come from the class you pass (size-4);
    # other HTML attributes land on the svg. The marks are decorative
    # (aria-hidden), so put the provider's name in the text beside them.
    # Claude and Gemini keep their brand colours as hex, since they are
    # brand marks and not theme colours; OpenAI follows currentColor.
    #
    # Adapted from assistant-ui's logos (MIT, Copyright (c) 2026 AgentbaseAI Inc.),
    # https://github.com/assistant-ui/assistant-ui.
    #
    # @example Beside a model name
    #   <%= assistant_ui_logos(provider: :claude, class: "size-4") %> Claude
    class Component < Poetry::Core::Component
      helper :assistant_ui_logos

      PROVIDERS = %i[claude openai gemini].freeze

      AGENT_RULES = [
        "provider: is :claude, :openai or :gemini; size the mark with a class such as size-4.",
        "The svg is aria-hidden: write the provider's name beside it."
      ].freeze

      option :provider, :symbol, default: :claude, doc: "Which mark to draw: :claude, :openai or :gemini."

      validates :provider, inclusion: { in: PROVIDERS }

      part "assistant-ui-logos", "The svg of the chosen provider's mark"

      private

      # Each Gemini mark has its own gradient, stable across a Turbo morph;
      # memoized, since poetry_instance_id returns a fresh id on every call.
      def gradient_id
        @gradient_id ||= poetry_instance_id("assistant-ui-logos-gemini")
      end
    end
  end
end
