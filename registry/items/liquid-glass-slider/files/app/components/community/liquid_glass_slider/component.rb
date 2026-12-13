# frozen_string_literal: true

module Community
  module LiquidGlassSlider
    # A range slider with a glass thumb: a small white pill at rest that
    # swells into a wide lens of clear glass while it is held, bending the
    # track and the fill beneath it and squashing and stretching with its
    # speed, then springs back to the pill when let go. A label sits above
    # the track's start and the value above its end, its digits rolling to
    # each new value on drums; an icon may sit at either end of the track.
    #
    # The control is Poetry's slider: a role=slider thumb that takes focus
    # and the keys (arrows, Home, End, Page Up and Page Down), labelled by
    # the label, and the hidden input that submits the value under name:.
    # The server renders it at the value with its track, fill and thumb,
    # which is the look until the glass has drawn and the whole look
    # without WebGL2. A Stimulus controller draws the track, the fill and
    # the glass into a canvas over it (one WebGL2 context for the page) and,
    # once it has drawn, marks the root data-liquid-glass-slider-ready: the
    # item's stylesheet then clears Poetry's track, fill and thumb, and the
    # canvas is the look. A press on the glass drags it from where it was
    # taken; a press on the track away from it jumps there first.
    #
    # Adapted from Liquid Glass's RangeSlider (MIT, Copyright (c) 2026
    # Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass,
    # its hook drawn through the liquid-glass-liquid-glass item's
    # glass_canvas module and its value rolling on that item's counter.
    #
    # @example The original's docs demo, in a form
    #   <%= liquid_glass_slider(name: "brightness", label: "Brightness", value: 40, start_icon: :moon, end_icon: :sun) %>
    # @example A green fill, a large track, and no value beside the label
    #   <%= liquid_glass_slider(name: "volume", value: 60, color: "#34c759", size: :lg, show_value: false) %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_slider

      # The track's height in px, by size: the glass scales with it.
      SIZES = { sm: 8, md: 12, lg: 18, xl: 26 }.freeze
      # The original's icon names that Lucide spells otherwise.
      ICONS = { close: :x, volume: :"volume-2" }.freeze

      AGENT_RULES = [
        "name: is required: it is what the hidden input submits the value under.",
        "label: names the slider and sits above the track; with label: blank, pass aria: { label: } (or \"aria-label\":).",
        "Listen for poetry:slider:change (every move) or poetry:slider:commit on the root, as with Poetry's slider.",
        "color: is any CSS colour or var() for the fill; unset, the fill is the theme's primary."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--liquid-glass-slider" do
            register
            value :size, from: :size_name
            value :min, from: :min_number
            value :max, from: :max_number
            value :step, from: :step_number
            value :color, if: :color?
            value :rest_frost, from: :rest_frost_amount
            value :lens_scale, from: :lens_scale_amount
            value :refraction, from: :refraction_amount
            value :dispersion, from: :dispersion_amount
            value :rim_intensity, from: :rim_intensity_amount
            value :magnification, from: :magnification_amount
            value :motion_stretch, from: :motion_stretch_amount
            value :motion_smoothing, from: :motion_smoothing_amount
            value :press_speed, from: :press_speed_amount
            value :press_bounce, from: :press_bounce_amount
          end
        end
        on :label do
          controller(:"community--liquid-glass-slider") { action :focus, on: :click }
        end
        on :area do
          controller :"community--liquid-glass-slider" do
            target :area
            action :press, on: :pointerdown
            action :move, on: :pointermove
            action :release, on: %i[pointerup pointercancel]
          end
        end
        on :canvas do
          controller(:"community--liquid-glass-slider") { target :canvas }
        end
      end

      option :name, :string, required: true, doc: "The form name the hidden input submits the value under."
      option :value, :float, default: 50.0, doc: "The value when rendered."
      option :min, :float, default: 0.0, doc: "The track's lower bound."
      option :max, :float, default: 100.0, doc: "The track's upper bound; must exceed min:."
      option :step, :float, default: 1.0, doc: "The step a key and a drag move it by."
      option :label, :string, default: "Volume", doc: "The text above the track, which names it; blank hides it."
      option :show_value, :boolean, default: true,
                                    doc: "Shows the value beside the label, its digits rolling to each new value."
      option :size, :symbol, default: :md, doc: ":sm, :md, :lg or :xl: a track 8, 12, 18 or 26 px tall."
      option :color, :string, doc: "The fill: any CSS colour or var() (the theme's primary when unset)."
      option :start_icon, :symbol, doc: "A Lucide icon before the track (the original's names too: close, volume)."
      option :end_icon, :symbol, doc: "A Lucide icon after the track."
      option :rest_frost, :float, default: 1.0, doc: "The thumb at rest: 1 a white pill, 0 clear glass."
      option :lens_scale, :float, default: 1.0,
                                  doc: "The held lens's size, 0.57 (no taller than the pill) to 1; its optics shrink with it."
      option :refraction, :float, default: 37.0, doc: "How far the held lens bends what lies beneath."
      option :dispersion, :float, default: 0.12, doc: "The held lens's colour fringing."
      option :rim_intensity, :float, default: 0.55, doc: "The rim light of the lens."
      option :magnification, :float, default: 0.0, doc: "The held lens's zoom."
      option :motion_stretch, :float, default: 3.0, doc: "How much the glass squashes and stretches with its speed."
      option :motion_smoothing, :float, default: 30.0, doc: "How tightly the glass follows the value."
      option :press_speed, :float, default: 16.0, doc: "The speed of the spring that opens and closes the lens."
      option :press_bounce, :float, default: 0.4, doc: "The bounce of that spring, 0 to 1."

      validates :size, inclusion: { in: SIZES.keys }

      part "liquid-glass-slider", "The field: the label row over the track row",
           states: {
             "data-size" => { condition: "always - size:", values: SIZES.keys.map(&:to_s) },
             "data-color" => { condition: "set when color: is" },
             "data-liquid-glass-slider-ready" => { condition: "once the glass has drawn: Poetry's slider gives way to the canvas" }
           },
           vars: {
             "--liquid-glass-slider-fill" => "The fill: color:, else the theme's primary",
             "--liquid-glass-slider-track" => "The track: the foreground at 18%"
           }
      part "liquid-glass-slider-header", "The row of the label and the value"
      part "liquid-glass-slider-label", "The label, which names the slider"
      part "liquid-glass-slider-row", "The track between its icons"
      part "liquid-glass-slider-area", "Holds Poetry's slider and the canvas; takes the press and the drag, and shows the focus ring"
      part "liquid-glass-slider-canvas", "The canvas the track, the fill and the glass are drawn in"

      # The field's size and own colour, for the stylesheet. Every aria-*
      # attribute passed in goes to the thumb instead.
      def root_attributes
        attrs = { "data-size" => size_name }
        attrs["data-color"] = "" if color?
        super(attrs).except(*aria_keys)
      end

      # The label's id, the thumb's aria-labelledby.
      def label_id = @label_id ||= "#{poetry_instance_id("liquid-glass-slider")}-label"

      # Whether the row over the track shows (a label or the value).
      def header? = label.present? || show_value

      # The value beside the label: the kit's counter at the rounded value,
      # its drums turning the way the value goes.
      def value_counter
        Community::LiquidGlassLiquidGlass::Component.counter(counter_number, follow: true, class: css(:value))
      end

      # One end's icon at the track's size, or nil.
      def track_icon(given)
        return if given.blank?

        name = ICONS.fetch(given.to_sym, given.to_sym)
        render(Poetry::Ui::Icon::Component.new(name: name, class: classnames(css(:icon), css(:"icon_#{size_name}"))))
      end

      # Poetry's slider: the value, the keys, the thumb's name and the hidden
      # input, its thumb kept inside the track as the glass is.
      def slider_options
        named = labelled? ? { labelled_by: label_id } : { label: aria_label }
        { name: name, value: value.to_f, min: min.to_f, max: max.to_f, step: step.to_f, thumb_alignment: :edge,
          class: css(:slider), **named }
      end

      private

      def size_name = SIZES.key?(size&.to_sym) ? size.to_s : "md"

      def number(given) = given.to_f == given.to_f.to_i ? given.to_f.to_i : given.to_f

      def min_number = number(min)

      def max_number = number(max)

      def step_number = number(step)

      def counter_number = value.to_f.round

      def color? = color.present?

      def labelled? = label.present?

      def rest_frost_amount = rest_frost.to_f

      def lens_scale_amount = lens_scale.to_f

      def refraction_amount = refraction.to_f

      def dispersion_amount = dispersion.to_f

      def rim_intensity_amount = rim_intensity.to_f

      def magnification_amount = magnification.to_f

      def motion_stretch_amount = motion_stretch.to_f

      def motion_smoothing_amount = motion_smoothing.to_f

      def press_speed_amount = press_speed.to_f

      def press_bounce_amount = press_bounce.to_f

      # The aria-* attributes passed to the helper.
      def aria_keys = @html_attributes.to_attributes.keys.map(&:to_s).grep(/\Aaria-/)

      # The caller's aria-label, which names the thumb when there is no label.
      def aria_label = @html_attributes.to_attributes.transform_keys(&:to_s)["aria-label"]
    end
  end
end
