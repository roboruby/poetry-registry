# frozen_string_literal: true

module Community
  module MagicuiParticles
    # A field of small dots drawn on a canvas that fills its box. Each dot
    # drifts slowly, fades in to its own opacity, fades out near the edges,
    # and leans toward the mouse by its own magnetism, so the field parts
    # around the cursor. Decoration only: aria-hidden and out of pointer
    # events. The canvas is drawn by a Stimulus controller through
    # poetry-motion's canvas pattern, so it is sized to its box at the
    # device pixel ratio, refilled when the box changes size, paused off
    # screen and in hidden tabs, and one still frame under reduced motion.
    # The dots take the text color. As in the original, the field shows
    # twice quantity: dots (it makes the number twice over and keeps both).
    #
    # Adapted from Magic UI's particles (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Behind a hero
    #   <div class="relative flex h-96 items-center justify-center overflow-hidden rounded-lg border">
    #     <%= magicui_particles(quantity: 100, ease: 80) %>
    #     <h1 class="relative z-10">Particles</h1>
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_particles

      AGENT_RULES = [
        "Decoration: it fills the width and height of its parent, so give the parent a size, and position: relative if the content sits over it.",
        "The dots take the text color; set it with a text-* class or color:. A lower staticity: pulls harder toward the mouse; a higher ease: follows it more slowly."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-particles" do
            register
            value :quantity
            value :staticity
            value :ease
            value :size
            value :vx
            value :vy
          end
        end
        on :canvas do
          controller :"community--magicui-particles" do
            target :canvas
          end
        end
      end

      option :quantity, :integer, default: 100, doc: "How many dots, drawn twice over as the original draws them (100 shows 200)."
      option :staticity, :float, default: 50, doc: "How little the dots follow the mouse; lower pulls them harder."
      option :ease, :float, default: 50, doc: "How slowly the dots catch up with the mouse; higher is slower."
      option :size, :float, default: 0.4, doc: "The smallest dot radius in pixels; each dot adds 0 or 1 to it."
      option :vx, :float, default: 0, doc: "A steady horizontal drift, in pixels per frame at 60 fps."
      option :vy, :float, default: 0, doc: "A steady vertical drift, in pixels per frame at 60 fps."
      option :color, :string, doc: "Any CSS color for the dots; the text color when left out."

      validates :quantity, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 2000 }
      validates :staticity, :ease, numericality: { greater_than: 0 }
      validates :size, numericality: { greater_than: 0 }

      part "magicui-particles", "The region the canvas fills"
      part "magicui-particles-canvas", "The aria-hidden canvas the dots are drawn on"

      # The root: decoration, hidden from assistive technology.
      def root_attributes
        super("aria-hidden" => "true", "style" => ("color: #{color}" if color.present?))
      end
    end
  end
end
