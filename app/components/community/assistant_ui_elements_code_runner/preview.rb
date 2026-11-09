# frozen_string_literal: true

module Community
  module AssistantUiElementsCodeRunner
    class Preview < Poetry::Core::Preview::Base
      CODE = "puts [1, 2, 3].sum"

      def idle = render_component(language: "ruby", code: CODE, run_url: "/runs/1/run")

      def running = render_component(language: "ruby", code: CODE, state: "running", output: [ "Booting", "Loading" ])

      def ok = render_component(language: "ruby", code: CODE, state: "ok", output: [ "6" ], duration_ms: 42, run_url: "/runs/1/run")

      def error = render_component(language: "ruby", code: CODE, state: "error", output: [ "boom (RuntimeError)" ], duration_ms: 118)
    end
  end
end
