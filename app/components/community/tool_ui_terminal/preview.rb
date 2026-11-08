# frozen_string_literal: true

module Community
  module ToolUiTerminal
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(command: "bundle exec rspec", cwd: "~/app", exit_code: 0, duration_ms: 2_340,
          stdout: "\e[32m42 examples, 0 failures\e[0m\n\nFinished in 2.31 seconds")
      end
    end
  end
end
