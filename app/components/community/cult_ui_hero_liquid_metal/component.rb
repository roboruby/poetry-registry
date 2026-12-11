# frozen_string_literal: true

module Community
  module CultUiHeroLiquidMetal
    # A split hero for a product page: a heading in two lines, a paragraph,
    # a call to action and a row of tech-stack badges on one side, and on
    # the other a tall column in which Paper's Liquid Metal shader turns an
    # image's shapes into polished chrome, its stripes flowing over them
    # with red and blue fringes, straight on the page. Below the desktop
    # breakpoint the column gives way to a wide visual behind the bottom of
    # the hero, faded into the page at its top.
    #
    # The server renders the text, the button and the badges. Each visual
    # holds a canvas over a fallback, the plain image on the shader's back
    # colour. A Stimulus controller on the visual the breakpoint shows
    # works out how deep each point of the image's shapes lies (the way the
    # shader reads it), draws the shader in WebGL2 and hides the fallback,
    # and runs its clock while the visual is on screen, the tab is visible
    # and motion is not reduced (one still frame then). The hidden visual
    # holds no WebGL context.
    #
    # The shader's settings merge as the original's do: each visual's own
    # defaults, then the options given at the root (width:, scale: ...),
    # then desktop_shader: or mobile_shader:. The phone's visual always
    # fills its box, so width: and height: reach only the desktop column.
    #
    # Adapted from cult-ui's hero-liquid-metal (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Its shader
    # is Paper's Liquid Metal, from @paper-design/shaders 0.0.81
    # (Apache-2.0, Copyright 2026 Paper), https://github.com/paper-design/shaders,
    # powered by Paper Shaders. The original's composable parts (heading,
    # description, actions, badges, the two visuals) are this component's
    # options and its description block.
    #
    # @example The original's hero, with its own icon
    #   <%= cult_ui_hero_liquid_metal(image: image_url("logo.svg")) %>
    # @example Its words and its button, the desktop visual tuned
    #   <%= cult_ui_hero_liquid_metal(image: image_url("logo.svg"), sr_title: "Acme", title: "Cursor for",
    #                                 subtitle: "Marketing", description: "Draft, review and ship campaigns.",
    #                                 cta: { label: "Start free", href: "/signup", target: nil, rel: nil },
    #                                 tech_stack: [ { name: "Rails", version: "v8" } ],
    #                                 desktop_shader: { scale: 0.8, speed: 0.7, color_tint: "#4f46e5" }) %>
    # @example Markup in the paragraph
    #   <%= cult_ui_hero_liquid_metal(image: image_url("logo.svg")) do |hero| %>
    #     <% hero.with_description do %>Built with <span class="font-medium">Rails</span>.<% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_hero_liquid_metal

      # The desktop column's shader: a 1280 by 720 box centred in the
      # column, on nothing, its chrome tinted teal.
      DESKTOP_SHADER = { width: 1280, height: 720, color_back: "#ffffff00", color_tint: "#2c5d72", repetition: 6,
                         softness: 0.8, shift_red: 1, shift_blue: -1, distortion: 0.4, contour: 0.4, angle: 0,
                         speed: 1, scale: 0.6 }.freeze
      # The phone's visual: the shader fills its box, the image a little larger.
      MOBILE_SHADER = { color_back: "#ffffff00", color_tint: "#2c5d72", repetition: 6, softness: 0.8, shift_red: 1,
                        shift_blue: -1, distortion: 0.4, contour: 0.4, angle: 0, speed: 1, scale: 0.68 }.freeze
      # The shader's settings an option at the root or a visual's hash may give.
      SHADER_KEYS = %i[width height image color_back color_tint repetition softness shift_red shift_blue distortion
                       contour angle speed scale].freeze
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
        "A split hero: image: (required) is the picture the shader turns to metal, a logo whose shapes stand on a " \
        "clear ground (the shader reads the image's transparency), and it must answer CORS for the shader to read " \
        "it (an asset of the app's own does).",
        "Words: sr_title:, title:, subtitle:, description: (or a with_description block for markup); show_cta: " \
        "and cta: { label:, href:, target:, rel: } over the original's; show_badges: and tech_stack: " \
        "[{ name:, version:, logo: :nextjs or :ai_sdk }].",
        "The shader's settings (width, height, image, color_back, color_tint, repetition, softness, shift_red, " \
        "shift_blue, distortion, contour, angle, speed, scale) go at the root for both visuals, or in " \
        "desktop_shader: / mobile_shader: for one; each visual's own defaults come first. width: and height: size " \
        "only the desktop column's box."
      ].freeze

      use_stimulus do
        on :desktop do
          controller :"community--cult-ui-hero-liquid-metal" do
            register
            value :image, from: :desktop_image
            value :tint, from: :desktop_tint
            value :back, from: :desktop_back
            value :speed, from: :desktop_speed
            value :params, from: :desktop_params_json
            value :box, from: :desktop_box_json
          end
        end
        on :mobile do
          controller :"community--cult-ui-hero-liquid-metal" do
            register
            value :image, from: :mobile_image
            value :tint, from: :mobile_tint
            value :back, from: :mobile_back
            value :speed, from: :mobile_speed
            value :params, from: :mobile_params_json
          end
        end
        on :canvas do
          controller(:"community--cult-ui-hero-liquid-metal") { target :canvas }
        end
      end

      option :image, :string, required: true,
                              doc: "The picture the shader turns to metal: its opaque shapes on a clear ground. It " \
                                   "must answer CORS for the shader to read it, and shows plain until then."
      option :sr_title, :string, default: "AI SDK Agents", doc: "The page heading for assistive technology (a hidden h1)."
      option :title, :string, default: "AI SDK Agents", doc: "The heading's first line."
      option :subtitle, :string, default: "Copy and Paste", doc: "The heading's second line."
      option :description, :string,
             doc: "The paragraph under the heading; the original's words when blank, and with_description for markup."
      option :show_cta, :boolean, default: true, doc: "Whether the call to action shows."
      option :cta, ActiveModel::Type::Value.new, default: {}.freeze,
                                                 doc: "The call to action over the original's: label:, href:, target: " \
                                                      "and rel: (nil drops target or rel)."
      option :show_badges, :boolean, default: true, doc: "Whether the tech-stack badges show (from the desktop breakpoint up)."
      option :tech_stack, ActiveModel::Type::Value.new, default: TECH_STACK,
                                                        doc: "The badges: name:, an optional version:, and logo: :nextjs " \
                                                             "or :ai_sdk for the original's logos."
      option :width, :integer, doc: "The width of the desktop shader's box in pixels (1280), never more than the column."
      option :height, :integer, doc: "The height of the desktop shader's box in pixels (720), centred on the column."
      option :color_back, :string, doc: "The colour round the image's shapes, a CSS colour (clear)."
      option :color_tint, :string, doc: "The colour the chrome is burnt with, a CSS colour (#2c5d72)."
      option :repetition, :float, doc: "How many stripes cross the shapes (6)."
      option :softness, :float, doc: "How soft the stripes' edges are, 0 to 1 (0.8)."
      option :shift_red, :float, doc: "How far the red fringe shifts from the stripes, -1 to 1 (1)."
      option :shift_blue, :float, doc: "How far the blue fringe shifts from the stripes, -1 to 1 (-1)."
      option :distortion, :float, doc: "How much noise bends the stripes, 0 to 1 (0.4)."
      option :contour, :float, doc: "How strongly the stripes follow the shapes' edges, 0 to 1 (0.4)."
      option :angle, :float, doc: "The stripes' direction, in degrees (0)."
      option :speed, :float, doc: "How fast the stripes flow (1); 0 holds them."
      option :scale, :float, doc: "The image's size in its box: 0.6 on the desktop column, 0.68 on the phone."
      option :desktop_shader, ActiveModel::Type::Value.new, default: {}.freeze,
                                                            doc: "The desktop column's settings, over the root's."
      option :mobile_shader, ActiveModel::Type::Value.new, default: {}.freeze,
                                                           doc: "The phone's visual's settings, over the root's."

      validate :known_values

      part "cult-ui-hero-liquid-metal", "The section: the copy above, the phone's visual behind it (isolate)"
      part "cult-ui-hero-liquid-metal-container", "The grid: one column, then the copy beside the visual from lg: up"
      part "cult-ui-hero-liquid-metal-content", "The copy's column"
      part "cult-ui-hero-liquid-metal-heading-wrap", "The heading's box"
      part "cult-ui-hero-liquid-metal-heading", "The visible heading: title:, a break, subtitle:"
      part "cult-ui-hero-liquid-metal-description-wrap", "The paragraph's box"
      part "cult-ui-hero-liquid-metal-description", "The paragraph"
      part "cult-ui-hero-liquid-metal-cta-wrap", "The call to action's row"
      part "cult-ui-hero-liquid-metal-cta", "The box round Poetry's button"
      part "cult-ui-hero-liquid-metal-badges-wrap", "The badges' row, shown from lg: up"
      part "cult-ui-hero-liquid-metal-badges", "The badges, Poetry's outline badge wearing the original's card look"
      part "cult-ui-hero-liquid-metal-badge-icon", "A badge's logo"
      part "cult-ui-hero-liquid-metal-visual", "The desktop visual's column, shown from lg: up"
      part "cult-ui-hero-liquid-metal-desktop", "The desktop visual, rounded full; data-drawn once the shader has drawn"
      part "cult-ui-hero-liquid-metal-mobile", "The phone's visual behind the hero's foot, hidden from lg: up; " \
                                               "data-drawn once the shader has drawn"
      part "cult-ui-hero-liquid-metal-fade", "The page's background fading the phone's visual in at its top"
      part "cult-ui-hero-liquid-metal-fallback", "Under a canvas: the back colour and the plain image, hidden once drawn"
      part "cult-ui-hero-liquid-metal-image", "The plain image in the fallback"
      part "cult-ui-hero-liquid-metal-canvas", "The canvas the shader draws on"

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

      # A visual's attributes: its part, aria-hidden, and its back colour
      # and scale as custom properties where they are not that visual's
      # defaults (the fallback reads them).
      def visual_attributes(part)
        settings, defaults = part == :desktop ? [ desktop, DESKTOP_SHADER ] : [ mobile, MOBILE_SHADER ]
        properties = []
        unless settings[:color_back] == defaults[:color_back]
          properties << "--community-cult-ui-hero-liquid-metal-back: #{settings[:color_back]}"
        end
        unless settings[:scale].to_f == defaults[:scale].to_f
          properties << "--community-cult-ui-hero-liquid-metal-scale: #{settings[:scale].to_f}"
        end
        attrs = { "aria-hidden" => "true" }
        attrs["style"] = properties.join("; ") if properties.any?
        element_attributes(part, attrs)
      end

      # The desktop column's settings: its defaults, the root's, then desktop_shader:.
      def desktop = @desktop ||= DESKTOP_SHADER.merge(root_shader, symbolized(desktop_shader))

      # The phone's settings: its defaults, the root's, then mobile_shader:.
      def mobile = @mobile ||= MOBILE_SHADER.merge(root_shader, symbolized(mobile_shader))

      private

      def base_id = @base_id ||= poetry_instance_id("cult-ui-hero-liquid-metal")

      def symbolized(hash) = (hash || {}).to_h.transform_keys(&:to_sym)

      # The shader's settings given at the root.
      def root_shader
        SHADER_KEYS.each_with_object({}) do |key, given|
          value = public_send(key)
          given[key] = value unless value.nil?
        end
      end

      def desktop_image = desktop[:image].to_s

      def mobile_image = mobile[:image].to_s

      def desktop_tint = desktop[:color_tint].to_s

      def mobile_tint = mobile[:color_tint].to_s

      def desktop_back = desktop[:color_back].to_s

      def mobile_back = mobile[:color_back].to_s

      def desktop_speed = desktop[:speed].to_f

      def mobile_speed = mobile[:speed].to_f

      def desktop_params_json = params(desktop).to_json

      def mobile_params_json = params(mobile).to_json

      # The desktop column's box, which the column shows the middle of.
      def desktop_box_json = [ desktop[:width].to_i, desktop[:height].to_i ].to_json

      # The shader's numbers, keyed by its uniforms' names.
      def params(settings)
        { repetition: settings[:repetition].to_f, softness: settings[:softness].to_f,
          shiftRed: settings[:shift_red].to_f, shiftBlue: settings[:shift_blue].to_f,
          distortion: settings[:distortion].to_f, contour: settings[:contour].to_f, angle: settings[:angle].to_f,
          scale: settings[:scale].to_f }
      end

      def known_values
        { desktop_shader: desktop_shader, mobile_shader: mobile_shader }.each do |name, hash|
          unknown = symbolized(hash).keys - SHADER_KEYS
          errors.add(name, "takes #{SHADER_KEYS.join(", ")}, not #{unknown.join(", ")}") if unknown.any?
        end
        { desktop: desktop, mobile: mobile }.each do |name, settings|
          errors.add(:image, "is blank for the #{name} visual") if settings[:image].to_s.strip.empty?
          bad = [ settings[:color_back].to_s, settings[:color_tint].to_s ].reject { _1.match?(COLOR) }
          errors.add(:color_tint, "#{bad.first.inspect} is not a CSS colour") if bad.any?
          errors.add(:scale, "must be above 0") unless settings[:scale].to_f.positive?
        end
        errors.add(:width, "must be above 0") unless desktop[:width].to_i.positive?
        errors.add(:height, "must be above 0") unless desktop[:height].to_i.positive?
        unknown = badges.filter_map { _1[:logo] }.map(&:to_sym) - LOGOS
        errors.add(:tech_stack, "logo: takes #{LOGOS.join(" or ")}, not #{unknown.first.inspect}") if unknown.any?
      end
    end
  end
end
