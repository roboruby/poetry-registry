# frozen_string_literal: true

module Community
  module AssistantUiElementsCodeDiff
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(filename: "greeter.rb", additions: 1, deletions: 1,
                         lines: [ { kind: "context", text: "class Greeter" },
                                 { kind: "removed", text: "  def hi = 'hi'" },
                                 { kind: "added", text: "  def hi(name) = \"hi #{name}\"" },
                                 { kind: "context", text: "end" } ])
      end
    end
  end
end
