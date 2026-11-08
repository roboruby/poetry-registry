# frozen_string_literal: true

module Community
  module MagicuiTextReveal
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(text: "Magic UI will change the way you design.")
      end
    end
  end
end
