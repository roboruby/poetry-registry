# frozen_string_literal: true

module Community
  module AssistantUiElementsTerminalBlock
    class Preview < Poetry::Core::Preview::Base
      LINES = [ "Running 3 tests in parallel", "\e[32m...\e[0m", "\e[1m3 runs, 0 failures\e[0m" ].freeze

      def done = render_component(command: "bin/rails test", cwd: "~/shop", lines: LINES, visible_count: 3, done: true, duration_ms: 3210)

      def running = render_component(command: "bundle install", lines: LINES, visible_count: 1, done: false, variant: :ink)

      def failed
        render_component(command: "bin/rails db:migrate", lines: LINES, stderr: [ "bin/rails aborted!" ], visible_count: 4,
                         done: true, exit_code: 1, max_collapsed_lines: 2, truncated: true)
      end
    end
  end
end
