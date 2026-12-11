# frozen_string_literal: true

module Community
  module CultUiTerminalAnimation
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def always_dark
        render_component(always_dark: true, default_tab: 5, hide_cursor_on_complete: false)
      end

      def two_tabs
        render_component(tabs: [
          { label: "install", command: "bundle install",
            lines: [ { text: "Bundle complete! 42 Gemfile dependencies.", color: "#22ff73", delay: 400 } ] },
          { label: "test", command: "bin/rails test",
            lines: [ { text: "", delay: 80 }, { text: "12 runs, 40 assertions, 0 failures", delay: 300 } ] }
        ])
      end
    end
  end
end
