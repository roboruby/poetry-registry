# frozen_string_literal: true

module Community
  module AssistantUiElementsSettingsPanel
    # A small settings card: a model pill row, a system prompt, a temperature
    # slider and a list of switches. Each control posts its own small form when
    # its url is given; without the url it is display-only, as in the original.
    #
    # Adapted from @assistant-ui/elements-settings-panel (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_settings_panel(model: "Sonnet", models: %w[Haiku Sonnet], system_prompt: "Be brief.", temperature: 0.7, toggles: [], model_url: "/settings/model") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_settings_panel

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "toggles: are hashes {key:, label:, detail:, on:}; temperature clamps to 0..2 and shows one decimal.",
        "Each *_url: (model, system_prompt, temperature, toggle) makes that control a POST form (fields model, system_prompt, temperature, key); absent, the control is display-only."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-settings-panel" do
            register
          end
        end
      end

      option :model, :string, default: nil, doc: "The current model."
      option :models, ActiveModel::Type::Value.new, default: [], doc: "Model names."
      option :system_prompt, :string, default: "", doc: "The system prompt text."
      option :temperature, :float, default: 0.0, doc: "Temperature, clamped to 0..2."
      option :toggles, ActiveModel::Type::Value.new, default: [], doc: "Switches {key:, label:, detail:, on:}."
      option :model_url, :string, default: nil, doc: "POST target for choosing a model."
      option :system_prompt_url, :string, default: nil, doc: "POST target for the edited prompt, sent when the field is left."
      option :temperature_url, :string, default: nil, doc: "POST target for the temperature, sent when the slider is released."
      option :toggle_url, :string, default: nil, doc: "POST target for flipping a switch (field key)."
      option :id, :string, default: nil, doc: "DOM id of the root."

      part "assistant-ui-elements-settings-panel", "The root"
      part "assistant-ui-elements-settings-panel-models", "The model pill row"
      part "assistant-ui-elements-settings-panel-model", "One model (aria-pressed or aria-current marks the chosen one)"
      part "assistant-ui-elements-settings-panel-system-prompt", "The prompt textarea"
      part "assistant-ui-elements-settings-panel-temperature", "The temperature slider"
      part "assistant-ui-elements-settings-panel-temperature-value", "The temperature readout"
      part "assistant-ui-elements-settings-panel-toggles", "The switch list"
      part "assistant-ui-elements-settings-panel-toggle", "One switch row"
      part "assistant-ui-elements-settings-panel-switch", "The switch (aria-checked is its state)"
      part "assistant-ui-elements-settings-panel-knob", "The switch knob"

      def model_items = Array(models).map(&:to_s)
      def toggle_items = Array(toggles).map { |toggle| toggle.to_h.symbolize_keys }
      def level = RANGE.clamp(temperature, 0, 2)
      def readout = format("%.1f", level)
      def range_value = level.to_f == level.to_i ? level.to_i : level
      def chosen?(option) = option == model.to_s
      def mono = SURFACES::MONO
      def field = SURFACES::FIELD
    end
  end
end
