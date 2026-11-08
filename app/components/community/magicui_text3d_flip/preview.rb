# frozen_string_literal: true

module Community
  module MagicuiText3dFlip
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(text: "Hover over me", flip_text_class: "text-muted-foreground")
      def from_center = render_component(text: "Text 3D Flip", as: :h2, rotate_direction: :top, stagger_from: "center")
    end
  end
end
