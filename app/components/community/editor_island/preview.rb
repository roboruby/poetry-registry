# frozen_string_literal: true

module Community
  module EditorIsland
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(input: "preview_body") { "<p>Hello <strong>island</strong></p>".html_safe }
      end
    end
  end
end
