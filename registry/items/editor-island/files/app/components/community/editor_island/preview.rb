# frozen_string_literal: true

module Community
  module EditorIsland
    class Preview < Poetry::Core::Preview::Base
      # The shell as the server renders it; the editor mounts over it in a
      # host that registered the island controller.
      def default
        render_component(name: "post[body]", value: "<p>Hello <strong>island</strong></p>")
      end
    end
  end
end
