# frozen_string_literal: true

module Community
  module CultUiHeroStaticRadialGradient
    # A split hero for a product page: a heading in two lines, a paragraph,
    # a call to action and a row of tech-stack badges on one side, and on
    # the other a tall pill in which Paper's Static Radial Gradient shader
    # draws a round blob, mint at its centre through lime to pink at its
    # rim, on a fine grain, straight on the page's background. Below the
    # desktop breakpoint the pill gives way to a wide band of the same
    # gradient behind the bottom of the hero, faded into the page at its top.
    #
    # The server renders the text, the button and the badges. Each visual
    # holds a canvas over a fallback, a soft round blob of the palette on
    # the shader's back colour. A Stimulus controller on the visual the
    # breakpoint shows draws the shader in WebGL2 and hides the fallback.
    # The shader reads no clock, so nothing moves: it draws again only when
    # the visual is resized or a setting changes. The hidden visual holds no
    # WebGL context.
    #
    # The shader's settings merge as the original's do: each visual's own
    # defaults, then desktop_shader: or mobile_shader:. The phone's visual
    # always fills its box, so width: and height: reach only the desktop
    # pill.
    #
    # Adapted from cult-ui's hero-static-radial-gradient (MIT, Copyright (c)
    # 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Its
    # shader is Paper's Static Radial Gradient, from @paper-design/shaders
    # 0.0.81 (Apache-2.0, Copyright 2026 Paper),
    # https://github.com/paper-design/shaders, powered by Paper Shaders. The
    # original's composable parts (heading, description, actions, badges,
    # the two visuals) are this component's options and its description
    # block.
    #
    # @example The original's hero
    #   <%= cult_ui_hero_static_radial_gradient %>
    # @example Its words and its button, the pill tuned
    #   <%= cult_ui_hero_static_radial_gradient(sr_title: "Acme", title: "Cursor for", subtitle: "Marketing",
    #                                description: "Draft, review and ship campaigns.",
    #                                cta: { label: "Start free", href: "/signup", target: nil, rel: nil },
    #                                tech_stack: [ { name: "Rails", version: "v8" } ],
    #                                desktop_shader: { colors: %w[#ed40b3 #6ef7cc], radius: 0.8 }) %>
    # @example Markup in the paragraph
    #   <%= cult_ui_hero_static_radial_gradient do |hero| %>
    #     <% hero.with_description do %>Built with <span class="font-medium">Rails</span>.<% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_hero_static_radial_gradient

      # The original's blob: pink at the rim, lime, then mint at the centre.
      PALETTE = %w[#ed40b3 #adfa1e #6ef7cc].freeze
      # The phone's visual: the shader fills its box, on nothing.
      MOBILE_SHADER = { colors: PALETTE, color_back: "#ffffff00", radius: 0.98, focal_distance: 0, focal_angle: 0,
                        falloff: 0.9, mixing: 0.7, distortion: 0, distortion_shift: 0, distortion_freq: 12,
                        grain_mixer: 1, grain_overlay: 0.5 }.freeze
      # The desktop pill's shader: the same, in a 1280 by 720 box centred
      # in the pill.
      DESKTOP_SHADER = { width: 1280, height: 720, **MOBILE_SHADER }.freeze
      # The shader's settings a visual's hash may give.
      SHADER_KEYS = DESKTOP_SHADER.keys.freeze
      # The call to action the original shows.
      CTA = { label: "Check it out today", href: "https://aisdkagents.com", target: "_blank",
              rel: "noopener noreferrer" }.freeze
      TECH_STACK = [ { name: "Next.js", version: "v16", logo: :nextjs }.freeze,
                     { name: "AI SDK", version: "v6", logo: :ai_sdk }.freeze ].freeze
      # The logos a badge can draw, as the original draws them inline.
      LOGOS = %i[nextjs ai_sdk].freeze
      # The most colours the shader blends.
      MAX_COLORS = 10
      # A colour is a CSS colour or a var() of one: words, digits, #, and the
      # punctuation of a colour function.
      COLOR = %r{\A[#\w\s().,%+\-/]+\z}

      AGENT_RULES = [
        "A split hero: copy and badges beside a pill holding a round gradient blob on grain (Paper's Static " \
        "Radial Gradient shader) from lg: up, and a band of the same gradient behind the hero's foot below it.",
        "Words: sr_title:, title:, subtitle:, description: (or a with_description block for markup); show_cta: " \
        "and cta: { label:, href:, target:, rel: } over the original's; show_badges: and tech_stack: " \
        "[{ name:, version:, logo: :nextjs or :ai_sdk }].",
        "The shader's settings (width, height, colors, color_back, radius, focal_distance, focal_angle, falloff, " \
        "mixing, distortion, distortion_shift, distortion_freq, grain_mixer, grain_overlay) go in desktop_shader: " \
        "or mobile_shader:, over that visual's defaults. width: and height: size only the desktop pill's box."
      ].freeze

      use_stimulus do
        on :desktop do
          controller :"community--cult-ui-hero-static-radial-gradient" do
            register
            value :colors, from: :desktop_colors_json
            value :back, from: :desktop_back
            value :params, from: :desktop_params_json
            value :box, from: :desktop_box_json
          end
        end
        on :mobile do
          controller :"community--cult-ui-hero-static-radial-gradient" do
            register
            value :colors, from: :mobile_colors_json
            value :back, from: :mobile_back
            value :params, from: :mobile_params_json
          end
        end
        on :canvas do
          controller(:"community--cult-ui-hero-static-radial-gradient") { target :canvas }
        end
      end

      option :sr_title, :string, default: "AI SDK Agents", doc: "The page heading for assistive technology (a hidden h1)."
      option :title, :string, default: "AI SDK Agents", doc: "The heading's first line."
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
                                                            doc: "The desktop pill's shader settings, over its defaults: " \
                                                                 "width, height, colors, color_back, radius, " \
                                                                 "focal_distance, focal_angle, falloff, mixing, " \
                                                                 "distortion, distortion_shift, distortion_freq, " \
                                                                 "grain_mixer, grain_overlay."
      option :mobile_shader, ActiveModel::Type::Value.new, default: {}.freeze,
                                                           doc: "The phone's visual's shader settings, over its defaults " \
                                                                "(the same keys but width and height)."

      validate :known_values

      part "cult-ui-hero-static-radial-gradient", "The section: the copy above, the phone's visual behind it (isolate)"
      part "cult-ui-hero-static-radial-gradient-container", "The grid: one column, then the copy beside the pill from lg: up"
      part "cult-ui-hero-static-radial-gradient-content", "The copy's column"
      part "cult-ui-hero-static-radial-gradient-heading-wrap", "The heading's box"
      part "cult-ui-hero-static-radial-gradient-heading", "The visible heading: title:, a break, subtitle:"
      part "cult-ui-hero-static-radial-gradient-description-wrap", "The paragraph's box"
      part "cult-ui-hero-static-radial-gradient-description", "The paragraph"
      part "cult-ui-hero-static-radial-gradient-cta-wrap", "The call to action's row"
      part "cult-ui-hero-static-radial-gradient-cta", "The box round Poetry's button"
      part "cult-ui-hero-static-radial-gradient-badges-wrap", "The badges' row"
      part "cult-ui-hero-static-radial-gradient-badges", "The badges, Poetry's outline badge wearing the original's card look"
      part "cult-ui-hero-static-radial-gradient-badge-icon", "A badge's logo"
      part "cult-ui-hero-static-radial-gradient-visual", "The desktop pill's column, shown from lg: up"
      part "cult-ui-hero-static-radial-gradient-desktop", "The pill; data-drawn once the shader has drawn"
      part "cult-ui-hero-static-radial-gradient-mobile", "The phone's visual behind the hero's foot, hidden from lg: up; " \
                                                         "data-drawn once the shader has drawn"
      part "cult-ui-hero-static-radial-gradient-fade", "The page's background fading the phone's visual in at its top"
      part "cult-ui-hero-static-radial-gradient-fallback", "Under a canvas: the back colour and a soft round blob of " \
                                                           "the palette, hidden once drawn"
      part "cult-ui-hero-static-radial-gradient-blob", "The fallback's blob, a radial gradient of the palette"
      part "cult-ui-hero-static-radial-gradient-canvas", "The canvas the shader draws on"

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

      # A visual's attributes: its part, aria-hidden, and its back colour,
      # palette and radius as custom properties where they are not that
      # visual's defaults (the fallback reads them).
      def visual_attributes(part)
        settings = part == :desktop ? desktop : mobile
        properties = []
        unless settings[:color_back] == MOBILE_SHADER[:color_back]
          properties << "--community-cult-ui-hero-static-radial-gradient-back: #{settings[:color_back]}"
        end
        unless (colors = palette(settings)) == PALETTE
          # The blob runs from its centre, the palette's last colour, out to
          # its rim, the first. A gradient needs two stops: one colour is
          # given twice.
          stops = colors.reverse
          properties << "--community-cult-ui-hero-static-radial-gradient-colors: #{(stops.one? ? stops * 2 : stops).join(", ")}"
        end
        unless settings[:radius].to_f == MOBILE_SHADER[:radius]
          properties << "--community-cult-ui-hero-static-radial-gradient-radius: #{settings[:radius].to_f}"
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

      def base_id = @base_id ||= poetry_instance_id("cult-ui-hero-static-radial-gradient")

      def symbolized(hash) = (hash || {}).to_h.transform_keys(&:to_sym)

      def desktop_colors_json = palette(desktop).to_json

      def mobile_colors_json = palette(mobile).to_json

      def desktop_back = desktop[:color_back].to_s

      def mobile_back = mobile[:color_back].to_s

      def desktop_params_json = params(desktop).to_json

      def mobile_params_json = params(mobile).to_json

      # The desktop pill's box, which the pill shows the middle of.
      def desktop_box_json = [ desktop[:width].to_i, desktop[:height].to_i ].to_json

      def palette(settings) = Array(settings[:colors]).map { _1.to_s.strip }

      # The shader's numbers, keyed by the original's names; the controller
      # maps them to uniforms.
      def params(settings)
        { radius: settings[:radius].to_f, focalDistance: settings[:focal_distance].to_f,
          focalAngle: settings[:focal_angle].to_f, falloff: settings[:falloff].to_f, mixing: settings[:mixing].to_f,
          distortion: settings[:distortion].to_f, distortionShift: settings[:distortion_shift].to_f,
          distortionFreq: settings[:distortion_freq].to_f, grainMixer: settings[:grain_mixer].to_f,
          grainOverlay: settings[:grain_overlay].to_f }
      end

      def known_values
        { desktop_shader: [ desktop_shader, desktop, SHADER_KEYS ],
          mobile_shader: [ mobile_shader, mobile, MOBILE_SHADER.keys ] }.each do |name, (hash, settings, allowed)|
          unknown = symbolized(hash).keys - allowed
          errors.add(name, "takes #{allowed.join(", ")}, not #{unknown.join(", ")}") if unknown.any?
          colors = palette(settings)
          errors.add(name, "colors: takes one to #{MAX_COLORS} colours") unless (1..MAX_COLORS).cover?(colors.size)
          bad = (colors + [ settings[:color_back].to_s ]).reject { _1.match?(COLOR) }
          errors.add(name, "#{bad.first.inspect} is not a CSS colour") if bad.any?
          errors.add(name, "radius: must be above 0") unless settings[:radius].to_f.positive?
        end
        unless desktop[:width].to_i.positive? && desktop[:height].to_i.positive?
          errors.add(:desktop_shader, "width: and height: must be above 0")
        end
        unknown = badges.filter_map { _1[:logo] }.map(&:to_sym) - LOGOS
        errors.add(:tech_stack, "logo: takes #{LOGOS.join(" or ")}, not #{unknown.first.inspect}") if unknown.any?
      end
    end
  end
end
