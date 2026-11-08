# frozen_string_literal: true

module Community
  module ToolUiParameterSlider
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "audio-eq", sliders: [
          { id: "bass", label: "Bass", min: -12, max: 12, step: 0.5, value: 3, unit: "dB", precision: 1 },
          { id: "mid", label: "Mid", min: -12, max: 12, step: 0.5, value: -2, unit: "dB", precision: 1 },
          { id: "volume", label: "Volume", min: 0, max: 100, value: 70, unit: "%" }
        ])
      end

      def model_settings
        render_component(id: "model", sliders: [
          { id: "temperature", label: "Temperature", min: 0, max: 2, step: 0.1, value: 0.7, precision: 1 },
          { id: "max_tokens", label: "Max tokens", min: 256, max: 8192, step: 256, value: 2048 }
        ], actions: [ { id: "reset", label: "Reset", variant: :ghost }, { id: "apply", label: "Run again" } ])
      end
    end
  end
end
