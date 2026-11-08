# frozen_string_literal: true

module Community
  module MagicuiTerminal
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |terminal|
          terminal.with_typing_animation("> bundle install")
          terminal.with_animated_span(class: "text-success") { "Bundle complete! 42 Gemfile dependencies." }
          terminal.with_typing_animation("Ready.", class: "text-muted-foreground")
        end
      end

      def still
        render_component(animate: false) do |terminal|
          terminal.with_typing_animation("> bin/rails db:migrate")
          terminal.with_animated_span(class: "text-success") { "== CreateUsers: migrated (0.0042s)" }
        end
      end
    end
  end
end
