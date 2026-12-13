# frozen_string_literal: true

module Community
  module LiquidGlassLiquidGlass
    # A surface of liquid glass, and the core every Liquid Glass item builds
    # on. Clear glass bends the page behind it, with a rim that catches the
    # light and a soft shadow; tinted glass is painted in the element's own
    # CSS background. It swells under the pointer, grows when pressed and,
    # held and dragged, follows the pointer a little way and swings back.
    #
    # The server renders the finished, readable surface: for clear glass a
    # translucent fill, a hairline and a backdrop blur. A Stimulus controller
    # draws the glass into the canvas inside it (one WebGL2 context for the
    # page) and, once the first frame is drawn, the item's stylesheet drops
    # that look for the glass. Without WebGL2, with disabled: true, or before
    # that frame, the CSS look stays. Reduced motion draws the glass with
    # every spring at rest.
    #
    # Other components make their own root a glass host through the class
    # methods: host_data (the root's data: hash), host_class (the look
    # before the glass draws, and the text that follows its tone) and
    # canvas_attributes (the canvas to render inside that root). The class
    # method counter renders the kit's rolling number (GlassCounter), which
    # is not glass: its digits roll to each new value on drums.
    #
    # Adapted from Liquid Glass's GlassLayer (MIT, Copyright (c) 2026 Bilal
    # Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass: its
    # engine, page snapshot and glass layer are ported as modules beside the
    # controller.
    #
    # @example A pill of clear glass
    #   <%= liquid_glass_liquid_glass(tint: 0, class: "inline-flex h-12 items-center px-6 font-semibold") { "Clear glass" } %>
    # @example Another component's root as a glass host (here Poetry's button)
    #   <% glass = Community::LiquidGlassLiquidGlass::Component %>
    #   <%= poetry_button(variant: :ghost, data: glass.host_data(tint: 0.6), class: glass.host_class) do %>
    #     <%= tag.canvas(**glass.canvas_attributes) %>
    #     Get started
    #   <% end %>
    # @example A number that rolls to the value a button sets
    #   <%= Community::LiquidGlassLiquidGlass::Component.counter(52.1, id: "distance", locales: "en-US") %>
    #   <%= poetry_button(type: "button", command: "--set", commandfor: "distance", value: 214) { "Month" } %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_liquid_glass

      IDENTIFIER = "community--liquid-glass-liquid-glass"
      # The counter's controller, and the class of its reel (the core's css).
      COUNTER_IDENTIFIER = "community--liquid-glass-liquid-glass-counter"
      COUNTER_REEL = "community-liquid-glass-liquid-glass-reel"
      MATERIALS = %i[clear tinted].freeze
      DROPLETS = %i[none apart merged].freeze

      AGENT_RULES = [
        "The block is the surface's content; class: sizes it and gives its corners (rounded-full unless told otherwise).",
        "Tinted glass takes its colour from the surface's own CSS background: pass a bg-* class with material: :tinted.",
        "To make another component's root glass, merge host_data(...) into its data:, add host_class to its classes " \
        "and render tag.canvas(**canvas_attributes) inside it; never render liquid_glass_liquid_glass inside a button.",
        "Focus rings on a glass host are outlines (outline-ring): once the glass draws, its box-shadow is dropped."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--liquid-glass-liquid-glass" do
            register
            value :material, from: :material_name
            value :tint, from: :tint_amount
            value :blur, from: :blur_amount
            value :swell, from: :swell_flag
            value :pull, from: :pull_flag
            value :live, true, if: :live
            value :disabled, true, if: :disabled
            value :backdrop, if: :backdrop
            value :slack, from: :slack_text, if: :slack
            value :except, if: :except
            value :trigger, if: :trigger
            value :rest_height, from: :rest_height_px, if: :rest_height
            value :droplet, from: :droplet_name, if: :droplet?
            value :optics, from: :optics_text, if: :optics
            value :pulse_hold, from: :pulse_hold_seconds, if: :pulse_hold
          end
        end
        on :canvas do
          controller(:"community--liquid-glass-liquid-glass") { target :canvas }
        end
      end

      option :tag, :symbol, default: :div, doc: "The surface's element."
      style :material, default: :clear, required: true, variants: MATERIALS,
                       doc: ":clear bends the page behind it; :tinted is painted in the surface's own CSS background."
      option :tint, :float, default: 0.6, doc: "Clear glass: how much tint covers what it shows, 0 (none) to 1 (solid)."
      option :blur, :float, default: 0.0, doc: "Clear glass: a frost of this many px over what it shows."
      option :swell, :boolean, default: true, doc: "Swells under the pointer and grows when pressed."
      option :pull, :boolean, default: true, doc: "Held and dragged, it follows the pointer a little way and swings back."
      option :live, :boolean, default: false, doc: "Clear glass: paints what lies behind it again on every frame (animated content)."
      option :disabled, :boolean, default: false, doc: "Keeps the surface's CSS look and draws no glass."
      option :backdrop, :string, doc: "Clear glass: a selector of the ancestor whose content it bends (the page when unset)."
      option :slack, ActiveModel::Type::Value.new,
             doc: "Clear glass that travels over a still page: px of room in its picture of the page, or " \
                  "{ x:, y:, fixed_width: }."
      option :except, :string, doc: "Clear glass: a selector of elements left out of what it bends."
      option :trigger, :string, doc: "A selector of the ancestor that takes the hover and the press (the surface when unset)."
      option :rest_height, :float, doc: "Shades the glass as if it were this many px tall (its own height when unset)."
      option :droplet, :symbol, default: :none,
                                doc: ":apart or :merged: the surface's data-liquid-glass-drop child as a gooey droplet."
      option :optics, ActiveModel::Type::Value.new,
             doc: "Fine tuning, the original's GlassOptics with snake_case keys: tint_color:, border_color:, " \
                  "border_alpha:, refraction:, saturation:, shadow:, dark: { tint: } and the rest."
      option :pulse_hold, :float, doc: "How long a pulse stays swollen, in seconds (0.16 when unset)."

      validates :droplet, inclusion: { in: DROPLETS }
      validates :tint, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

      part "liquid-glass-liquid-glass", "The glass's host: its CSS look until the glass draws",
           states: {
             "data-liquid-glass-host" => { condition: "always - marks the host the glass reads" },
             "data-material" => { condition: "always - material:", values: MATERIALS.map(&:to_s) },
             "data-liquid-glass-ready" => { condition: "once the glass's first frame is drawn" },
             "data-liquid-glass-tone" => { condition: "clear glass, once measured: the colour it ends up",
                                           values: %w[light dark] }
           }
      part "liquid-glass-liquid-glass-canvas", "The canvas the glass is drawn in, placed and sized by the controller"

      # The data: hash that makes another component's root a glass host:
      # the controller, its values and the host marker. Takes the surface's
      # glass options.
      def self.host_data(material: :clear, tint: 0.6, blur: 0, swell: true, pull: true, live: false, disabled: false,
                         backdrop: nil, slack: nil, except: nil, trigger: nil, rest_height: nil, droplet: :none,
                         optics: nil, pulse_hold: nil)
        values = {
          material: material.to_s, tint: tint.to_f, blur: blur.to_f, swell: swell == true, pull: pull == true,
          live: (true if live), disabled: (true if disabled), backdrop: backdrop.presence,
          slack: (slack_json(slack) unless slack.nil?), except: except.presence, trigger: trigger.presence,
          rest_height: rest_height&.to_f, droplet: (droplet.to_s unless droplet.to_s == "none"),
          optics: (optics_json(optics) if optics.present?), pulse_hold: pulse_hold&.to_f
        }.compact
        { controller: IDENTIFIER, liquid_glass_host: "" }
          .merge(values.transform_keys { :"#{IDENTIFIER.tr("-", "_")}_#{_1}_value" })
      end

      # The classes a glass host wears for its look before the glass draws
      # (clear glass: a translucent fill, a hairline, a shadow and a backdrop
      # blur), with its text following the tone of the glass once drawn.
      # Tinted glass wears none: its own bg-* class is the tint.
      def self.host_class(material: :clear) = material.to_sym == :clear ? Style::CLEAR : ""

      # The canvas the glass is drawn in, for a glass host another component
      # renders: tag.canvas(**canvas_attributes) anywhere inside the host
      # (the controller makes it the host's first child).
      def self.canvas_attributes
        { "aria-hidden" => "true",
          data: { slot: "liquid-glass-liquid-glass-canvas", "#{IDENTIFIER.tr("-", "_")}_target": "canvas" } }
      end

      # A number whose digits roll to their new value, each on a drum of
      # 0-9 (the original's GlassCounter): the number formatted on the
      # server, in an aria-hidden reel and in a visually hidden copy that
      # is read out, with the counter's controller, which turns the reel's
      # digits into drums. Write its value
      # (data-community--liquid-glass-liquid-glass-counter-value-value) from
      # any controller, render a new one in a stream or a morph, or command
      # it from a button (command: "--set", commandfor: its id, value:).
      # follow: turns the drums the way the value went; locales: and
      # format: are Intl.NumberFormat's (format: in snake_case). html: are
      # the element's attributes (id:, class:).
      def self.counter(value, follow: false, locales: nil, format: nil, **html)
        key = COUNTER_IDENTIFIER.tr("-", "_")
        values = { value: value, follow: (true if follow), locales: locales.presence,
                   format: (camelized(format.to_h).to_json if format.present?) }.compact
        data = { controller: COUNTER_IDENTIFIER, action: "command->#{COUNTER_IDENTIFIER}#command",
                 slot: "liquid-glass-liquid-glass-counter" }
               .merge(values.transform_keys { :"#{key}_#{_1}_value" })
        text = counter_text(value, format: format)
        view = ActionController::Base.helpers
        view.content_tag(:span, **html.except(:data), data: data.merge(html.fetch(:data, {}))) do
          view.safe_join([ view.content_tag(:span, text, class: COUNTER_REEL, "aria-hidden": "true"),
                           view.content_tag(:span, text, class: "sr-only") ])
        end
      end

      # The counter's number as the server writes it before any script:
      # Intl.NumberFormat's default in English (at most three decimals, or
      # format:'s minimum_ and maximum_fraction_digits, and commas between
      # thousands unless use_grouping: false). Other locales and styles show
      # once the counter's controller has formatted it.
      def self.counter_text(value, format: nil)
        given = format.to_h.transform_keys { _1.to_s.underscore }
        least = given.fetch("minimum_fraction_digits", 0).to_i
        most = [ given.fetch("maximum_fraction_digits", [ least, 3 ].max).to_i, least ].max
        digits = Kernel.format("%.#{most}f", value.to_f.round(most))
        whole, fraction = digits.split(".")
        fraction = fraction.to_s.sub(/0+\z/, "").ljust(least, "0")
        whole = whole.gsub(/(\d)(?=(\d{3})+\z)/, '\1,') unless given["use_grouping"] == false
        fraction.empty? ? whole : "#{whole}.#{fraction}"
      end

      # slack: as the controller reads it: px, or JSON of { x, y, fixedWidth }.
      def self.slack_json(slack) = slack.is_a?(Hash) ? camelized(slack).to_json : slack.to_f.to_s

      # optics: as JSON, its keys in the original's camelCase.
      def self.optics_json(optics) = camelized(optics.to_h).to_json

      # A hash with snake_case keys, its keys (and those of a hash inside it) in camelCase.
      def self.camelized(hash)
        hash.to_h { |key, value| [ key.to_s.camelize(:lower), value.is_a?(Hash) ? camelized(value) : value ] }
      end

      # The host: the glass's marker and its material.
      def root_attributes
        super({ "data-liquid-glass-host" => "", "data-material" => material_name })
      end

      private

      def material_name = material.to_s

      def tint_amount = tint.to_f

      def blur_amount = blur.to_f

      def swell_flag = swell == true

      def pull_flag = pull == true

      def slack_text = self.class.slack_json(slack)

      def rest_height_px = rest_height.to_f

      def droplet_name = droplet.to_s

      def droplet? = droplet.to_s != "none"

      def optics_text = self.class.optics_json(optics)

      def pulse_hold_seconds = pulse_hold.to_f
    end
  end
end
