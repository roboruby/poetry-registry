# frozen_string_literal: true

module Community
  module AssistantUiSyntaxHighlighter
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(code: "const sum = (a: number, b: number) => a + b;", language: "tsx")
      end

      def python
        render_component(code: "def greet(name):\n    print(f\"Hello, {name}\")", language: "python")
      end

      def unregistered
        render_component(code: "def greet(name)\n  puts name\nend", language: "ruby")
      end
    end
  end
end
