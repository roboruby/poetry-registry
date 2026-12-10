# frozen_string_literal: true

module Community
  module CultUiCanvasFractalGrid
    # A background of dots drawn on a canvas that ripple in a wave round the
    # pointer, with a grain and a glow that follows it, over an optional
    # layer of radial gradients that drift from one to the next and back.
    # The dots are cult-ui-bg-animated-fractal-dot-grid and the drifting
    # gradients cult-ui-bg-animated-gradient, both rendered inside this
    # box: the gradients, then a white radial light overlaid on them, then
    # the dots' muted surface multiplied over both, so the gradients show
    # through it as tints. The gradient layer is off unless
    # enable_gradient: is true, as in the original. The whole background
    # fades in over 1.5 seconds; the block's content sits above it. A
    # Stimulus controller shows and hides the gradient layer as its value
    # changes and copies the helper call that draws the grid as it is.
    #
    # Adapted from cult-ui's canvas-fractal-grid (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A hero over the dots
    #   <%= cult_ui_canvas_fractal_grid(class: "h-svh") do %>
    #     <h1 class="p-12 text-4xl font-semibold">Welcome</h1>
    #   <% end %>
    # @example The drifting gradients under the dots, over ten seconds
    #   <%= cult_ui_canvas_fractal_grid(enable_gradient: true, gradient_animation_duration: 10,
    #                                   dot_color: "var(--chart-2)", class: "h-[500px] rounded-lg bg-background") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_canvas_fractal_grid

      # The original's gradients: peach, coral and lilac round the middle;
      # sky, lavender and mint a little up and to the right; cyan, lemon
      # and pink a little down and to the left; each fading to transparent
      # at 75%.
      DEFAULT_GRADIENTS = [
        { center_x: 50, center_y: 50,
          stops: [ { color: "#FFD6A5", position: 0 }, { color: "#FFADAD", position: 25 },
                   { color: "#FFC6FF", position: 50 }, { color: "transparent", position: 75 } ] },
        { center_x: 60, center_y: 40,
          stops: [ { color: "#A0C4FF", position: 0 }, { color: "#BDB2FF", position: 25 },
                   { color: "#CAFFBF", position: 50 }, { color: "transparent", position: 75 } ] },
        { center_x: 40, center_y: 60,
          stops: [ { color: "#9BF6FF", position: 0 }, { color: "#FDFFB6", position: 25 },
                   { color: "#FFAFCC", position: 50 }, { color: "transparent", position: 75 } ] }
      ].freeze
      # The options the dots take, handed to cult-ui-bg-animated-fractal-dot-grid as they are.
      DOT_OPTIONS = %i[dot_size dot_spacing dot_opacity wave_intensity wave_radius dot_color glow_color noise
                       noise_opacity mouse_glow performance].freeze
      # The attribute that makes a composed part one of this controller's targets.
      TARGET = :"data-community--cult-ui-canvas-fractal-grid-target"

      AGENT_RULES = [
        "A decorative background that fills its own box: give it a height with class: (h-svh, h-[500px]) and put " \
        "the page's content in its block, which sits above the dots.",
        "The gradient layer is off by default, as in the original: pass enable_gradient: true to draw gradients: " \
        "under the dots, moving through them in gradient_animation_duration: seconds.",
        "With an id:, the dots are cult_ui_bg_animated_fractal_dot_grid with the id <id>-dots and the gradients " \
        "cult_ui_bg_animated_gradient with the id <id>-gradient: page controls tune them by those ids, as their own " \
        "docs say. A button with command: \"--copy\" and commandfor: the id copies this helper's call."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-canvas-fractal-grid" do
            register
            value :enable_gradient
            action :command, on: :command
          end
        end
        on :gradient do
          controller(:"community--cult-ui-canvas-fractal-grid") { target :gradient }
        end
      end

      option :dot_size, :float, default: 4.0, doc: "Each dot's diameter in pixels (smaller in a narrow window)."
      option :dot_spacing, :float, default: 20.0, doc: "Pixels from one dot to the next (more in a narrow window)."
      option :dot_opacity, :float, default: 0.3, doc: "The dots' opacity, 0 to 1; a dot in the wave glows up to twice as strong."
      option :wave_intensity, :float, default: 30.0, doc: "How far, in pixels, the wave pushes a dot."
      option :wave_radius, :float, default: 200.0, doc: "The wave's reach round the pointer, in pixels."
      option :dot_color, :string, default: "#6464ff", doc: "The dots' colour: any CSS colour, a theme token included."
      option :glow_color, :string, default: "#6464ff", doc: "The colour of the dots in the wave and of the pointer's glow."
      option :noise, :boolean, default: true, doc: "Lays a grain of turbulence over the dots."
      option :noise_opacity, :float, default: 0.03, doc: "The grain's opacity, 0 to 1."
      option :mouse_glow, :boolean, default: true, doc: "A soft glow in the glow colour that follows the pointer."
      option :performance, :symbol, default: :high,
                                    doc: "The level the dots start at: high draws every dot, medium every second, " \
                                         "low every third; the frame rate measured while they run moves it."
      option :enable_gradient, :boolean, default: false,
                                         doc: "Draws the gradients under the dots, with a white radial light " \
                                              "overlaid on them. Off, as in the original."
      option :gradients, ActiveModel::Type::Value.new, default: DEFAULT_GRADIENTS,
                                                      doc: "The gradients the layer moves through, in order: each " \
                                                           "{ center_x:, center_y:, stops: [{ color:, position: }] }, " \
                                                           "numbers in percent of the box. The original's three " \
                                                           "pastel gradients by default."
      option :gradient_animation_duration, :float, default: 20.0,
                                                   doc: "Seconds to pass from the first gradient to the last; the " \
                                                        "way back takes as long."

      validate :known_values

      part "cult-ui-canvas-fractal-grid", "The positioned box the background fills; its height comes from class:"
      part "cult-ui-canvas-fractal-grid-layer", "The decorative layer over the whole box, fading in: the gradients, " \
                                                "their light and the dots"
      part "cult-ui-canvas-fractal-grid-gradient", "The gradients and the light over them, hidden unless " \
                                                   "enable_gradient: is true"
      part "cult-ui-canvas-fractal-grid-overlay", "The white radial light overlaid on the gradients"
      part "cult-ui-canvas-fractal-grid-content", "The content above the background"

      def call
        element_tag(:div, **root_attributes) do
          safe_join([ layer, (element_tag(:div, content, **element_attributes(:content)) if content?) ].compact)
        end
      end

      private

      def layer
        element_tag(:div, **element_attributes(:layer, { "aria-hidden" => "true" })) do
          safe_join([ gradient, dots ])
        end
      end

      # The drifting gradients and the white light overlaid on them, under the dots.
      def gradient
        element_tag(:div, **element_attributes(:gradient, { "hidden" => (true unless enable_gradient) })) do
          safe_join([
            render(Community::CultUiBgAnimatedGradient::Component.new(
                     gradients: gradients, animation_duration: gradient_animation_duration,
                     **inner("gradient", "background")
                   )),
            element_tag(:div, "", **element_attributes(:overlay))
          ])
        end
      end

      def dots
        render Community::CultUiBgAnimatedFractalDotGrid::Component.new(
          **DOT_OPTIONS.to_h { [ _1, public_send(_1) ] }, **inner("dots", "dots")
        )
      end

      # What a composed part takes from this box: its place over the whole
      # box, an id after the root's when the root has one, and its name as
      # this controller's target.
      def inner(suffix, target)
        { class: "absolute inset-0 rounded-[inherit]", id: ("#{root_id}-#{suffix}" if root_id), TARGET => target }.compact
      end

      def root_id = @root_id ||= @html_attributes["id"].presence

      def known_values
        errors.add(:gradient_animation_duration, "must be above 0") unless gradient_animation_duration.to_f.positive?
        errors.add(:gradients, "must be a list") unless gradients.is_a?(Array)
      end
    end
  end
end
