# frozen_string_literal: true

module Community
  module AssistantUiShikiHighlighter
    class Preview < Poetry::Core::Preview::Base
      CODE = "def greet(name)\n  puts \"Hello, \#{name}\"\nend\n"

      def default = render_component(code: CODE, language: "ruby", part: { id: "p1", type: "text", status: "complete" })

      def streaming = render_component(code: "def greet(name)\n  puts", language: "ruby", part: { id: "p2", type: "text", status: "running" })
    end
  end
end
