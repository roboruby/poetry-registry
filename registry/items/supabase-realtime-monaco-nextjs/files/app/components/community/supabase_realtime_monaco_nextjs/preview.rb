# frozen_string_literal: true

module Community
  module SupabaseRealtimeMonacoNextjs
    class Preview < Poetry::Core::Preview::Base
      SAMPLE = "function greet(name) {\n  return `Hello, ${name}!`\n}\n\nconsole.log(greet(\"Supabase\"))\n"

      def default = render_component(channel: "preview-doc", value: SAMPLE, height: 320)

      def dark = render_component(channel: "preview-doc", value: SAMPLE, height: 320, theme: :dark)
    end
  end
end
