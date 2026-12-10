# frozen_string_literal: true

module Community
  module CultUiBorderBeamInput
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(placeholder: "Single input, line beam...")
      def md = render_component(placeholder: "Medium beam", beam_size: :md)
      def pill = render_component(placeholder: "Pill", pill: true, color_variant: :ocean)
      def inactive = render_component(placeholder: "Beam off", active: false)
    end
  end
end
