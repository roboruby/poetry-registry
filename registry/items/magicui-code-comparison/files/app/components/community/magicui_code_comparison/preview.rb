# frozen_string_literal: true

module Community
  module MagicuiCodeComparison
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          filename: "greeting.rb", language: "ruby",
          before_code: "def greet(name)\n  puts \"Hello \" + name # [!code --]\nend",
          after_code: "def greet(name)\n  puts \"Hello, \#{name}!\" # [!code ++]\nend # [!code focus]"
        )
      end
    end
  end
end
