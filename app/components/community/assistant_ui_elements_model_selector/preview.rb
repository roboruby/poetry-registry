# frozen_string_literal: true

module Community
  module AssistantUiElementsModelSelector
    class Preview < Poetry::Core::Preview::Base
      MODELS = [
        { id: "claude-opus", name: "Claude Opus 4.5", description: "Most capable for complex work", icon: :sparkles, efforts: true },
        { id: "gpt-5", name: "GPT-5", description: "Flagship reasoning model", icon: :bot,
          efforts: [ { id: "minimal", name: "Min" }, { id: "low", name: "Low" }, { id: "high", name: "High" } ] },
        { id: "gemini-flash", name: "Gemini 2.5 Flash", description: "Fast and affordable", icon: :zap }
      ].freeze

      def default
        render_component(models: MODELS, effort: "medium")
      end

      def searchable
        render_component(models: MODELS, value: "gpt-5", effort: "high", searchable: true)
      end

      def ghost_small
        render_component(models: MODELS, value: "gemini-flash", variant: :ghost, size: :sm)
      end
    end
  end
end
