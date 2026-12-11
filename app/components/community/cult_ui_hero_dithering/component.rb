# frozen_string_literal: true

module Community
  module CultUiHeroDithering
    # A split hero for a product page: a heading in two lines, a paragraph,
    # a call to action and a row of tech-stack badges on one side, and on
    # the other a tall pill in which Paper's Dithering shader turns a swirl
    # in two colours, drawn in coarse square cells through an ordered
    # dither. Below the desktop breakpoint the pill gives way to a wide
    # band of the same swirl behind the bottom of the hero, faded into the
    # page at its top.
    #
    # The server renders the text, the button and the badges. Each visual
    # holds a canvas over a fallback, the back colour washed with the front
    # colour. A Stimulus controller on the visual the breakpoint shows
    # draws the shader in WebGL2, hides the fallback, and runs its clock
    # while the visual is on screen, the tab is visible and motion is not
    # reduced (one still frame then). The hidden visual holds no WebGL
    # context.
    #
    # The shader's settings merge as the original's do: each visual's own
    # defaults, then desktop_shader: or mobile_shader:. The phone's visual
    # always fills its box, so width: and height: reach only the desktop
    # pill.
    #
    # The heading wears the original's pixel faces: font-pixel-circle on
    # the heading, font-pixel-square on the default title and the button.
    # They take effect where the host's theme defines --font-pixel-circle
    # and --font-pixel-square; elsewhere the theme's own font shows.
    #
    # Adapted from cult-ui's hero-dithering (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Its shader
    # is Paper's Dithering, from @paper-design/shaders 0.0.81 (Apache-2.0,
    # Copyright 2026 Paper), https://github.com/paper-design/shaders,
    # powered by Paper Shaders. The original's composable parts (heading,
    # description, actions, badges, the two visuals) are this component's
    # options and its description block.
    #
    # @example The original's hero
    #   <%= cult_ui_hero_dithering %>
    # @example Its words and its button, each visual tuned
    #   <%= cult_ui_hero_dithering(sr_title: "Acme", title: "Cursor for", subtitle: "Marketing",
    #                              description: "Draft, review and ship campaigns.",
    #                              cta: { label: "Start free", href: "/signup", target: nil, rel: nil },
    #                              tech_stack: [ { name: "Rails", version: "v8" } ],
    #                              desktop_shader: { color_front: "#8b5cf6", scale: 0.8, speed: 0.7 },
    #                              mobile_shader: { color_front: "#8b5cf6", speed: 0.65 }) %>
    # @example Markup in the paragraph
    #   <%= cult_ui_hero_dithering do |hero| %>
    #     <% hero.with_description do %>Built with <span class="font-medium">Rails</span>.<% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_hero_dithering

      # The desktop pill's shader: a 1280 by 720 box centred in the pill, a
      # blue swirl on black in a 4x4 ordered dither.
      DESKTOP_SHADER = { width: 1280, height: 720, color_back: "#000000", color_front: "#00b3ff", shape: :swirl,
                         type: "4x4", size: 2, speed: 1, scale: 0.6 }.freeze
      # The phone's visual: the shader fills its box, on nothing.
      MOBILE_SHADER = { color_back: "#00000000", color_front: "#00b3ff", shape: :swirl, type: "4x4", size: 2,
                        speed: 0.85, scale: 0.52 }.freeze
      # The shader's settings a visual's hash may give.
      SHADER_KEYS = %i[width height color_back color_front shape type size speed scale].freeze
      # The shapes the shader draws.
      SHAPES = %i[simplex warp dots wave ripple swirl sphere].freeze
      # The dithers: a random threshold, or a 2, 4 or 8 cell ordered (Bayer) one.
      TYPES = %w[random 2x2 4x4 8x8].freeze
      # The call to action the original shows.
      CTA = { label: "Check it out today", href: "https://aisdkagents.com", target: "_blank",
              rel: "noopener noreferrer" }.freeze
      TECH_STACK = [ { name: "Next.js", version: "v16", logo: :nextjs }.freeze,
                     { name: "AI SDK", version: "v6", logo: :ai_sdk }.freeze ].freeze
      # The logos a badge can draw, as the original draws them inline.
      LOGOS = %i[nextjs ai_sdk].freeze
      # A colour is a CSS colour or a var() of one: words, digits, #, and the
      # punctuation of a colour function.
      COLOR = %r{\A[#\w\s().,%+\-/]+\z}

      AGENT_RULES = [
        "A split hero with a dithered shader: the desktop pill and the phone's band behind the hero's foot.",
        "Words: sr_title:, title:, subtitle:, description: (or a with_description block for markup); show_cta: " \
        "and cta: { label:, href:, target:, rel: } over the original's; show_badges: and tech_stack: " \
        "[{ name:, version:, logo: :nextjs or :ai_sdk }].",
        "The shader's settings (width, height, color_back, color_front, shape, type, size, speed, scale) go in " \
        "desktop_shader: or mobile_shader:, over each visual's own defaults. width: and height: size only the " \
        "desktop pill's box.",
        "The pixel faces (font-pixel-circle, font-pixel-square) need --font-pixel-circle and --font-pixel-square " \
        "in the host's theme; without them the theme's font shows."
      ].freeze

      use_stimulus do
        on :desktop do
          controller :"community--cult-ui-hero-dithering" do
            register
            value :front, from: :desktop_front
            value :back, from: :desktop_back
            value :speed, from: :desktop_speed
            value :params, from: :desktop_params_json
            value :box, from: :desktop_box_json
          end
        end
        on :mobile do
          controller :"community--cult-ui-hero-dithering" do
            register
            value :front, from: :mobile_front
            value :back, from: :mobile_back
            value :speed, from: :mobile_speed
            value :params, from: :mobile_params_json
          end
        end
        on :canvas do
          controller(:"community--cult-ui-hero-dithering") { target :canvas }
        end
      end

      option :sr_title, :string, default: "AI SDK Agents", doc: "The page heading for assistive technology (a hidden h1)."
      option :title, :string,
             doc: "The heading's first line; the original's AI SDK Agents in the square pixel face when blank."
      option :subtitle, :string, default: "Copy and Paste", doc: "The heading's second line."
      option :description, :string,
             doc: "The paragraph under the heading; the original's words when blank, and with_description for markup."
      option :show_cta, :boolean, default: true, doc: "Whether the call to action shows."
      option :cta, ActiveModel::Type::Value.new, default: {}.freeze,
                                                 doc: "The call to action over the original's: label:, href:, target: " \
                                                      "and rel: (nil drops target or rel)."
      option :show_badges, :boolean, default: true, doc: "Whether the tech-stack badges show."
      option :tech_stack, ActiveModel::Type::Value.new, default: TECH_STACK,
                                                        doc: "The badges: name:, an optional version:, and logo: :nextjs " \
                                                             "or :ai_sdk for the original's logos."
      option :desktop_shader, ActiveModel::Type::Value.new, default: {}.freeze,
                                                            doc: "The desktop pill's settings over its defaults: width: " \
                                                                 "and height: (the box, 1280 by 720), color_back:, " \
                                                                 "color_front:, shape:, type:, size:, speed:, scale:."
      option :mobile_shader, ActiveModel::Type::Value.new, default: {}.freeze,
                                                           doc: "The phone's visual's settings over its defaults."

      validate :known_values

      part "cult-ui-hero-dithering", "The section: the copy above, the phone's visual behind it (isolate)"
      part "cult-ui-hero-dithering-container", "The grid: one column, then the copy beside the pill from lg: up"
      part "cult-ui-hero-dithering-content", "The copy's column"
      part "cult-ui-hero-dithering-heading-wrap", "The heading's box"
      part "cult-ui-hero-dithering-heading", "The visible heading in the circle pixel face: title:, a break, subtitle:"
      part "cult-ui-hero-dithering-title", "The default title in the square pixel face"
      part "cult-ui-hero-dithering-description-wrap", "The paragraph's box"
      part "cult-ui-hero-dithering-description", "The paragraph"
      part "cult-ui-hero-dithering-cta-wrap", "The call to action's row"
      part "cult-ui-hero-dithering-cta", "The box round Poetry's button, which wears the square pixel face"
      part "cult-ui-hero-dithering-badges-wrap", "The badges' row"
      part "cult-ui-hero-dithering-badges", "The badges, Poetry's outline badge wearing the original's card look"
      part "cult-ui-hero-dithering-badge-icon", "A badge's logo"
      part "cult-ui-hero-dithering-visual", "The desktop pill's column, shown from lg: up"
      part "cult-ui-hero-dithering-desktop", "The pill; data-drawn once the shader has drawn"
      part "cult-ui-hero-dithering-mobile", "The phone's visual behind the hero's foot, hidden from lg: up; " \
                                            "data-drawn once the shader has drawn"
      part "cult-ui-hero-dithering-fade", "The page's background fading the phone's visual in at its top"
      part "cult-ui-hero-dithering-fallback", "Under a canvas: the back colour washed with the front, hidden once drawn"
      part "cult-ui-hero-dithering-canvas", "The canvas the shader draws on: the pill's box centred on it, or the " \
                                            "phone's visual"

      # Markup for the paragraph in place of description: (bold words, a
      # link). The block is the paragraph's content.
      #
      # @return [self]
      def with_description(&block)
        @description_block = block
        self
      end

      # The paragraph's content: the block, description:, or the original's
      # words (nil; the template writes them).
      def description_content
        content
        return view_context.capture(&@description_block) if @description_block

        description.presence
      end

      # The call to action, the original's under the one given; a nil drops
      # target or rel.
      def call_to_action = @call_to_action ||= CTA.merge(symbolized(cta))

      # The badges, each a name, an optional version and an optional logo.
      def badges = Array(tech_stack).map { symbolized(_1) }

      # A logo's ids, asked for once: poetry_instance_id answers a new id
      # on every call.
      def icon_id(index, name) = "#{base_id}-#{index}-#{name}"

      # A visual's attributes: its part, aria-hidden, and its colours as
      # custom properties where they are not that visual's defaults (the
      # fallback reads them).
      def visual_attributes(part)
        settings, defaults = part == :desktop ? [ desktop, DESKTOP_SHADER ] : [ mobile, MOBILE_SHADER ]
        properties = %i[back front].filter_map do |name|
          value = settings[:"color_#{name}"].to_s
          "--community-cult-ui-hero-dithering-#{name}: #{value}" unless value == defaults[:"color_#{name}"]
        end
        attrs = { "aria-hidden" => "true" }
        attrs["style"] = properties.join("; ") if properties.any?
        element_attributes(part, attrs)
      end

      # The desktop pill's settings: its defaults, then desktop_shader:.
      def desktop = @desktop ||= DESKTOP_SHADER.merge(symbolized(desktop_shader))

      # The phone's settings: its defaults, then mobile_shader:.
      def mobile = @mobile ||= MOBILE_SHADER.merge(symbolized(mobile_shader))

      private

      def base_id = @base_id ||= poetry_instance_id("cult-ui-hero-dithering")

      def symbolized(hash) = (hash || {}).to_h.transform_keys(&:to_sym)

      def desktop_front = desktop[:color_front].to_s

      def mobile_front = mobile[:color_front].to_s

      def desktop_back = desktop[:color_back].to_s

      def mobile_back = mobile[:color_back].to_s

      def desktop_speed = desktop[:speed].to_f

      def mobile_speed = mobile[:speed].to_f

      def desktop_params_json = params(desktop).to_json

      def mobile_params_json = params(mobile).to_json

      # The desktop pill's box, which the pill shows the middle of.
      def desktop_box_json = [ desktop[:width].to_i, desktop[:height].to_i ].to_json

      # The shader's parameters, keyed by the controller's names.
      def params(settings)
        { shape: settings[:shape].to_s, type: settings[:type].to_s, size: settings[:size].to_f,
          scale: settings[:scale].to_f }
      end

      def known_values
        { desktop_shader: desktop_shader, mobile_shader: mobile_shader }.each do |name, hash|
          unknown = symbolized(hash).keys - SHADER_KEYS
          errors.add(name, "takes #{SHADER_KEYS.join(", ")}, not #{unknown.join(", ")}") if unknown.any?
        end
        { desktop: desktop, mobile: mobile }.each do |name, settings|
          bad = [ settings[:color_front].to_s, settings[:color_back].to_s ].reject { _1.match?(COLOR) }
          errors.add(:"#{name}_shader", "#{bad.first.inspect} is not a CSS colour") if bad.any?
          unless SHAPES.include?(settings[:shape].to_s.to_sym)
            errors.add(:"#{name}_shader", "shape: takes #{SHAPES.join(", ")}, not #{settings[:shape].inspect}")
          end
          unless TYPES.include?(settings[:type].to_s)
            errors.add(:"#{name}_shader", "type: takes #{TYPES.join(", ")}, not #{settings[:type].inspect}")
          end
          errors.add(:"#{name}_shader", "size: must be above 0") unless settings[:size].to_f.positive?
          errors.add(:"#{name}_shader", "scale: must be above 0") unless settings[:scale].to_f.positive?
        end
        errors.add(:desktop_shader, "width: must be above 0") unless desktop[:width].to_i.positive?
        errors.add(:desktop_shader, "height: must be above 0") unless desktop[:height].to_i.positive?
        unknown = badges.filter_map { _1[:logo] }.map(&:to_sym) - LOGOS
        errors.add(:tech_stack, "logo: takes #{LOGOS.join(" or ")}, not #{unknown.first.inspect}") if unknown.any?
      end
    end
  end
end
