# frozen_string_literal: true

module Community
  module MagicuiFloating3dParticles
    # A pseudo-3D particle field drawn on a canvas that fills its box:
    # dots orbit the vertical axis, drift upward and are projected in
    # perspective, so near ones are larger and far ones smaller. Decoration
    # only: aria-hidden and out of pointer events. The canvas is drawn by a
    # Stimulus controller through poetry-motion's canvas pattern, so it is
    # sized to its box at the device pixel ratio, paused off screen and in
    # hidden tabs, and one still frame under reduced motion. Below 768 px
    # the field thins to a fifth of its quantity.
    #
    # Adapted from Magic UI's floating-3d-particles (MIT, Copyright (c)
    # Magic UI), https://github.com/magicuidesign/magicui.
    #
    # @example Behind a hero
    #   <div class="relative h-96 overflow-hidden rounded-lg border">
    #     <%= magicui_floating_3d_particles(quantity: 300, depth: 0.7) %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_floating_3d_particles

      AGENT_RULES = [
        "Decoration: it fills the width and height of its parent, so give the parent a size, and position: relative if the content sits over it.",
        "color: is any CSS color (a theme variable works); depth: runs from 0 (flat) to 1 (strong perspective); a negative drift: falls."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-floating-3d-particles" do
            register
            value :quantity
            value :size
            value :opacity
            value :drift
            value :depth
          end
        end
        on :canvas do
          controller :"community--magicui-floating-3d-particles" do
            target :canvas
          end
        end
      end

      option :quantity, :integer, default: 400, doc: "Particles on a desktop viewport; a fifth of that under 768 px."
      option :color, :string, default: "var(--chart-1)", doc: "Any CSS color for the particles."
      option :size, :float, default: 5, doc: "Mean particle radius in pixels, varied by 40 percent either way."
      option :opacity, :float, default: 0.3, doc: "Mean particle opacity from 0 to 1, varied by 0.2 either way."
      option :drift, :float, default: 0.8, doc: "Vertical speed in pixels per frame at 60 fps; positive floats up, negative falls."
      option :depth, :float, default: 0.5, doc: "Depth intensity from 0 (flat) to 1 (strong perspective)."

      validates :quantity, numericality: { greater_than_or_equal_to: 0 }
      validates :size, numericality: { greater_than: 0 }
      validates :opacity, :depth, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

      part "magicui-floating3d-particles", "The region the canvas fills"
      part "magicui-floating3d-particles-canvas", "The aria-hidden canvas the particles are drawn on"

      # The root: decoration, hidden from assistive technology.
      def root_attributes
        super("aria-hidden" => "true", "style" => "color: #{color}")
      end
    end
  end
end
