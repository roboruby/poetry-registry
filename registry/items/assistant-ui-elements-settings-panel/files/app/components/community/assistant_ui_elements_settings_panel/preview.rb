# frozen_string_literal: true

module Community
  module AssistantUiElementsSettingsPanel
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          model: "Sonnet",
          models: %w[Haiku Sonnet Opus],
          system_prompt: "You are a concise assistant.",
          temperature: 0.7,
          toggles: [ { key: "web", label: "Web search", detail: "Let the model look things up", on: true }, { key: "memory", label: "Memory", detail: "Remember details across chats", on: false } ],
          model_url: "/settings/model", system_prompt_url: "/settings/system_prompt", temperature_url: "/settings/temperature", toggle_url: "/settings/toggle"
        )
      end
    end
  end
end
