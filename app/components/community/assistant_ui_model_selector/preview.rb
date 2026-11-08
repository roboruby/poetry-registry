# frozen_string_literal: true

module Community
  module AssistantUiModelSelector
    class Preview < Poetry::Core::Preview::Base
      MODELS = [
        { id: "claude-opus", name: "Claude Opus 4.5", description: "Most capable for complex work", icon: :sparkles, efforts: true },
        { id: "gpt-5", name: "GPT-5", description: "Flagship reasoning model", icon: :bot },
        { id: "gemini-flash", name: "Gemini 2.5 Flash", description: "Fast and affordable", icon: :zap }
      ].freeze

      def default
        render_component(models: MODELS, effort: "medium", variant: :ghost, size: :sm)
      end

      def searchable
        render_component(models: MODELS, value: "claude-opus", effort: "high", searchable: true)
      end
    end
  end
end
