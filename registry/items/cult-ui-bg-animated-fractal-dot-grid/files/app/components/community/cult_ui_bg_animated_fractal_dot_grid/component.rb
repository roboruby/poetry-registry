# frozen_string_literal: true

module Community
  module CultUiBgAnimatedFractalDotGrid
    # A background of dots drawn on a canvas that ripple round the pointer:
    # each dot within the wave's radius is pushed along its line from the
    # pointer and glows, and the wave runs outwards while the clock turns.
    # The grid fills the component's own box (give it a height with
    # class:) on the theme's muted surface, fades in over 1.5 seconds, and
    # the block's content sits above it. A grain of SVG turbulence and a
    # soft glow that follows the pointer lie over the dots, each switched
    # by an option. A Stimulus controller draws the grid at the box's
    # device pixels, pauses it off screen and in a hidden tab, draws one
    # still frame under reduced motion (the wave still follows the
    # pointer), and thins the grid when the frame rate falls, as the
    # original does.
    #
    # Adapted from cult-ui's bg-animated-fractal-dot-grid (MIT, Copyright (c)
    # 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A hero over the grid
    #   <%= cult_ui_bg_animated_fractal_dot_grid(class: "h-svh") do %>
    #     <h1 class="p-12 text-4xl font-semibold">Welcome</h1>
    #   <% end %>
    # @example Denser and stronger, in a theme colour, without the grain
    #   <%= cult_ui_bg_animated_fractal_dot_grid(dot_size: 5.5, dot_spacing: 13, dot_opacity: 0.7,
    #                                            wave_intensity: 99, dot_color: "var(--chart-2)",
    #                                            noise: false, class: "h-[500px] rounded-lg") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_bg_animated_fractal_dot_grid

      # The original's dots and glow, rgba(100, 100, 255, 1).
      COLOR = "#6464ff"
      # How many dots the grid steps over at each level: every one, every
      # second, every third.
      PERFORMANCES = %i[low medium high].freeze

      AGENT_RULES = [
        "A decorative background that fills its own box: give it a height with class: (h-svh, h-[500px]) and put " \
        "the page's content in its block, which sits above the dots.",
        "dot_color: and glow_color: take any CSS colour, theme tokens such as var(--chart-1) included; the dots' " \
        "opacity comes from dot_opacity:, not from the colour.",
        "With an id:, a control on the page tunes it at once: data-cult-ui-bg-animated-fractal-dot-grid-for: the " \
        "id and data-cult-ui-bg-animated-fractal-dot-grid-option: an option's name, on a poetry_slider, a " \
        "poetry_switch, a poetry_select or an input. A button with command: \"--copy\" and commandfor: the id " \
        "copies the helper call that draws the grid as it is."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-bg-animated-fractal-dot-grid" do
            register
            value :dot_size
            value :dot_spacing
            value :dot_opacity
            value :wave_intensity
            value :wave_radius
            value :dot_color
            value :glow_color
            value :noise
            value :noise_opacity
            value :mouse_glow
            value :performance
            action :command, on: :command
          end
        end
        on :canvas do
          controller(:"community--cult-ui-bg-animated-fractal-dot-grid") { target :canvas }
        end
        on :noise do
          controller(:"community--cult-ui-bg-animated-fractal-dot-grid") { target :noise }
        end
        on :grain do
          controller(:"community--cult-ui-bg-animated-fractal-dot-grid") { target :grain }
        end
        on :glow do
          controller(:"community--cult-ui-bg-animated-fractal-dot-grid") { target :glow }
        end
      end

      option :dot_size, :float, default: 4.0,
                                doc: "Each dot's diameter in pixels; three quarters of it in a window under 768 px, " \
                                     "nine tenths under 1024."
      option :dot_spacing, :float, default: 20.0,
                                   doc: "Pixels from one dot to the next; half as much again in a window under " \
                                        "768 px, a quarter more under 1024."
      option :dot_opacity, :float, default: 0.3, doc: "The dots' opacity, 0 to 1; a dot in the wave glows up to twice as strong."
      option :wave_intensity, :float, default: 30.0, doc: "How far, in pixels, the wave pushes a dot."
      option :wave_radius, :float, default: 200.0, doc: "The wave's reach round the pointer, in pixels."
      option :dot_color, :string, default: COLOR, doc: "The dots' colour: any CSS colour, a theme token included."
      option :glow_color, :string, default: COLOR, doc: "The colour of the dots in the wave and of the pointer's glow."
      option :noise, :boolean, default: true, doc: "Lays a grain of turbulence over the dots."
      option :noise_opacity, :float, default: 0.03, doc: "The grain's opacity, 0 to 1."
      option :mouse_glow, :boolean, default: true, doc: "A soft glow in the glow colour that follows the pointer."
      option :performance, :symbol, default: :high,
                                    doc: "The level the grid starts at: high draws every dot, medium every second, " \
                                         "low every third. While it runs, the frame rate it measures each second " \
                                         "sets the level (under 30 low, under 50 medium)."

      validate :known_values

      part "cult-ui-bg-animated-fractal-dot-grid", "The positioned box the grid fills; its height comes from class:"
      part "cult-ui-bg-animated-fractal-dot-grid-layer", "The decorative layer over the whole box: canvas, grain and " \
                                                         "glow, fading in"
      part "cult-ui-bg-animated-fractal-dot-grid-canvas", "The canvas the dots are drawn on, over the muted surface"
      part "cult-ui-bg-animated-fractal-dot-grid-noise", "The grain over the dots, hidden when noise: is off"
      part "cult-ui-bg-animated-fractal-dot-grid-grain", "The rectangle the turbulence fills, at the grain's opacity"
      part "cult-ui-bg-animated-fractal-dot-grid-glow", "The pointer's glow, hidden when mouse_glow: is off"
      part "cult-ui-bg-animated-fractal-dot-grid-halo", "The glow's wide, blurred circle"
      part "cult-ui-bg-animated-fractal-dot-grid-spot", "The glow's small, bright circle"
      part "cult-ui-bg-animated-fractal-dot-grid-content", "The content above the grid"

      def call
        element_tag(:div, **root_attributes) do
          safe_join([ layer, (element_tag(:div, content, **element_attributes(:content)) if content?) ].compact)
        end
      end

      private

      def layer
        element_tag(:div, **element_attributes(:layer, { "aria-hidden" => "true" })) do
          safe_join([ element_tag(:canvas, "", **element_attributes(:canvas)), grain, glow ])
        end
      end

      # The original's turbulence, over the whole box.
      def grain
        element_tag(:div, **element_attributes(:noise, { "hidden" => (true unless noise) })) do
          tag.svg(xmlns: "http://www.w3.org/2000/svg", width: "100%", height: "100%") do
            safe_join([
              tag.filter(id: noise_id) do
                tag.feTurbulence(type: "fractalNoise", baseFrequency: "0.65", numOctaves: "3", stitchTiles: "stitch")
              end,
              element_tag(:rect, "", **element_attributes(:grain, { "width" => "100%", "height" => "100%",
                                                                    "filter" => "url(##{noise_id})",
                                                                    "opacity" => noise_opacity.to_s }))
            ])
          end
        end
      end

      def glow
        element_tag(:div, **element_attributes(:glow, { "hidden" => (true unless mouse_glow) })) do
          safe_join([ element_tag(:div, "", **element_attributes(:halo)), element_tag(:div, "", **element_attributes(:spot)) ])
        end
      end

      def noise_id = @noise_id ||= "#{poetry_instance_id("cult-ui-bg-animated-fractal-dot-grid")}-noise"

      def known_values
        errors.add(:dot_spacing, "must be above 0") unless dot_spacing.to_f.positive?
        errors.add(:dot_size, "must not be below 0") if dot_size.to_f.negative?
        errors.add(:wave_radius, "must not be below 0") if wave_radius.to_f.negative?
        { dot_opacity: dot_opacity, noise_opacity: noise_opacity }.each do |name, number|
          errors.add(name, "runs from 0 to 1") unless (0..1).cover?(number.to_f)
        end
        errors.add(:performance, "#{performance.inspect} is not one of #{PERFORMANCES.join(", ")}") unless
          PERFORMANCES.include?(performance.to_s.to_sym)
        { dot_color: dot_color, glow_color: glow_color }.each do |name, color|
          errors.add(name, "is blank") if color.to_s.strip.empty?
        end
      end
    end
  end
end
