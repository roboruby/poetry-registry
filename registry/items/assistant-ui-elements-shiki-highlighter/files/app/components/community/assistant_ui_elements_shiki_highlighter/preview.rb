# frozen_string_literal: true

module Community
  module AssistantUiElementsShikiHighlighter
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(code: "def greet(name)\n  puts \"Hello, #{name}\"\nend", language: "ruby")
      end

      def highlighted
        render_component(code: "const a = 1;\nconst b = 2;\nconst c = a + b;", language: "typescript", highlight_lines: [ 2, 3 ])
      end

      def streaming
        render_component(code: "def greet(name)\n  puts", language: "ruby", streaming: true)
      end
    end
  end
end
