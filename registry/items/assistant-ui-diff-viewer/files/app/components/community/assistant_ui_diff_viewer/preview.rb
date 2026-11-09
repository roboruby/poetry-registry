# frozen_string_literal: true

module Community
  module AssistantUiDiffViewer
    class Preview < Poetry::Core::Preview::Base
      PATCH = <<~DIFF
        --- a/src/greet.ts
        +++ b/src/greet.ts
        @@ -1,3 +1,4 @@
         export function greet(name: string) {
        -  return "Hello, " + name;
        +  const greeting = `Hello, ${name}`;
        +  return greeting;
         }
      DIFF

      def default
        render_component(patch: PATCH)
      end

      def split
        render_component(patch: PATCH, view_mode: :split, show_icon: true)
      end

      def texts
        render_component(old_text: "a\nb\nc\n", new_text: "a\nB\nc\nd\n", new_name: "letters.txt")
      end
    end
  end
end
