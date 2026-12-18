# frozen_string_literal: true

module Community
  module SupabaseRealtimeMonacoNextjs
    class Preview < Poetry::Core::Preview::Base
      SAMPLE = "def greet(name)\n  \"Hello, \#{name}!\"\nend\n\nputs greet(\"Supabase\")\n"

      def default = render_component(value: SAMPLE, language: "ruby", height: 320)

      def dark = render_component(value: SAMPLE, language: "ruby", height: 320, theme: :dark)
    end
  end
end
