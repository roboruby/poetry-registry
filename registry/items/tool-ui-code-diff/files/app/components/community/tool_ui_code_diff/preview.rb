# frozen_string_literal: true

module Community
  module ToolUiCodeDiff
    class Preview < Poetry::Core::Preview::Base
      OLD = "export function greet(name: string) {\n  return \"Hello, \" + name;\n}\n"
      NEW = "export function greet(name: string, excited = false) {\n  const greeting = `Hello, ${name}`;\n  return excited ? `${greeting}!` : greeting;\n}\n"

      def default
        render_component(old_code: OLD, new_code: NEW, language: "typescript", filename: "greet.ts")
      end

      def split
        render_component(old_code: OLD, new_code: NEW, language: "typescript", filename: "greet.ts", diff_style: :split)
      end
    end
  end
end
