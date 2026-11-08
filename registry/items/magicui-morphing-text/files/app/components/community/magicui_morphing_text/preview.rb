# frozen_string_literal: true

module Community
  module MagicuiMorphingText
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(texts: %w[Hello Morphing Text Animation])
      end
    end
  end
end
