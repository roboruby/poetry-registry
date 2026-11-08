# frozen_string_literal: true

module Community
  module MagicuiStripedPattern
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(class: "text-muted-foreground/50")
      def right = render_component(direction: "right", class: "text-muted-foreground/50")
    end
  end
end
