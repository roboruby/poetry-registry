# frozen_string_literal: true

module Community
  module MagicuiHyperText
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(text: "Hyper Text")
      end

      def on_view
        render_component(text: "Hello world", as: :h2, start_on_view: true, delay: 200)
      end
    end
  end
end
