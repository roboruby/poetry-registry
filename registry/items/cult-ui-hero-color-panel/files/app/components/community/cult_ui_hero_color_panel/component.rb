# frozen_string_literal: true

module Community
  module CultUiHeroColorPanel
    # A split hero for a product page: a heading in two lines, a paragraph,
    # a call to action and a row of tech-stack badges on one side, and on
    # the other a tall pill in which Paper's Color Panels shader stacks
    # translucent panels of colour into a chevron that keeps opening and
    # folding, straight on the page's background. Below the desktop
    # breakpoint the pill gives way to a wide band of panels behind the
    # bottom of the hero, faded into the page at its top.
    #
    # The server renders the text, the button and the badges. Each visual
    # holds a canvas over a fallback, a soft chevron of the palette on the
    # shader's back colour. A Stimulus controller on the visual the
    # breakpoint shows draws the shader in WebGL2 and hides the fallback,
    # and runs its clock while the visual is on screen, the tab is visible
    # and motion is not reduced (one still frame then). The hidden visual
    # holds no WebGL context.
    #
    # The shader's settings merge as the original's do: each visual's own
    # defaults, then desktop_shader: or mobile_shader:. The phone's visual
    # always fills its box, so width: and height: reach only the desktop
    # pill.
    #
    # Adapted from cult-ui's hero-color-panel (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Its shader
    # is Paper's Color Panels, from @paper-design/shaders 0.0.81
    # (Apache-2.0, Copyright 2026 Paper), https://github.com/paper-design/shaders,
    # powered by Paper Shaders. The original's composable parts (heading,
    # description, actions, badges, the two visuals) are this component's
    # options and its description block.
    #
    # @example The original's hero
    #   <%= cult_ui_hero_color_panel %>
    # @example Its words and its button, the pill tuned
    #   <%= cult_ui_hero_color_panel(sr_title: "Acme", title: "Cursor for", subtitle: "Marketing",
    #                                description: "Draft, review and ship campaigns.",
    #                                cta: { label: "Start free", href: "/signup", target: nil, rel: nil },
    #                                tech_stack: [ { name: "Rails", version: "v8" } ],
    #                                desktop_shader: { colors: %w[#ed40b3 #6ef7cc], speed: 2 }) %>
    # @example Markup in the paragraph
    #   <%= cult_ui_hero_color_panel do |hero| %>
    #     <% hero.with_description do %>Built with <span class="font-medium">Rails</span>.<% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_hero_color_panel

      # The original's panels: pink, mint, lime and violet.
      PALETTE = %w[#ed40b3 #6ef7cc #adfa1e #b054de].freeze
      # The phone's visual: the shader fills its box, on nothing.
      MOBILE_SHADER = { colors: PALETTE, color_back: "#ffffff00", density: 5.03, angle1: 0.68, angle2: 0.28,
                        length: 1.13, edges: true, blur: 0.25, fade_in: 0.85, fade_out: 0.3, gradient: 0.56, speed: 4,
                        scale: 0.96, rotation: 180 }.freeze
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
      # The most colours the shader stacks.
      MAX_COLORS = 7
      # A colour is a CSS colour or a var() of one: words, digits, #, and the
      # punctuation of a colour function.
      COLOR = %r{\A[#\w\s().,%+\-/]+\z}

      AGENT_RULES = [
        "A split hero: copy and badges beside a pill of stacked colour panels (Paper's Color Panels shader) " \
        "from lg: up, and a band of panels behind the hero's foot below it.",
        "Words: sr_title:, title:, subtitle:, description: (or a with_description block for markup); show_cta: " \
        "and cta: { label:, href:, target:, rel: } over the original's; show_badges: and tech_stack: " \
        "[{ name:, version:, logo: :nextjs or :ai_sdk }].",
        "The shader's settings (width, height, colors, color_back, density, angle1, angle2, length, edges, blur, " \
        "fade_in, fade_out, gradient, speed, scale, rotation) go in desktop_shader: or mobile_shader:, over that " \
        "visual's defaults. width: and height: size only the desktop pill's box."
      ].freeze

      use_stimulus do
        on :desktop do
          controller :"community--cult-ui-hero-color-panel" do
            register
            value :colors, from: :desktop_colors_json
            value :back, from: :desktop_back
            value :speed, from: :desktop_speed
            value :params, from: :desktop_params_json
            value :box, from: :desktop_box_json
          end
        end
        on :mobile do
          controller :"community--cult-ui-hero-color-panel" do
            register
            value :colors, from: :mobile_colors_json
            value :back, from: :mobile_back
            value :speed, from: :mobile_speed
            value :params, from: :mobile_params_json
          end
        end
        on :canvas do
          controller(:"community--cult-ui-hero-color-panel") { target :canvas }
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
                                                                 "width, height, colors, color_back, density, angle1, " \
                                                                 "angle2, length, edges, blur, fade_in, fade_out, " \
                                                                 "gradient, speed, scale, rotation."
      option :mobile_shader, ActiveModel::Type::Value.new, default: {}.freeze,
                                                           doc: "The phone's visual's shader settings, over its defaults " \
                                                                "(the same keys but width and height)."

      validate :known_values

      part "cult-ui-hero-color-panel", "The section: the copy above, the phone's visual behind it (isolate)"
      part "cult-ui-hero-color-panel-container", "The grid: one column, then the copy beside the pill from lg: up"
      part "cult-ui-hero-color-panel-content", "The copy's column"
      part "cult-ui-hero-color-panel-heading-wrap", "The heading's box"
      part "cult-ui-hero-color-panel-heading", "The visible heading: title:, a break, subtitle:"
      part "cult-ui-hero-color-panel-description-wrap", "The paragraph's box"
      part "cult-ui-hero-color-panel-description", "The paragraph"
      part "cult-ui-hero-color-panel-cta-wrap", "The call to action's row"
      part "cult-ui-hero-color-panel-cta", "The box round Poetry's button"
      part "cult-ui-hero-color-panel-badges-wrap", "The badges' row"
      part "cult-ui-hero-color-panel-badges", "The badges, Poetry's outline badge wearing the original's card look"
      part "cult-ui-hero-color-panel-badge-icon", "A badge's logo"
      part "cult-ui-hero-color-panel-visual", "The desktop pill's column, shown from lg: up"
      part "cult-ui-hero-color-panel-desktop", "The pill; data-drawn once the shader has drawn"
      part "cult-ui-hero-color-panel-mobile", "The phone's visual behind the hero's foot, hidden from lg: up; " \
                                              "data-drawn once the shader has drawn"
      part "cult-ui-hero-color-panel-fade", "The page's background fading the phone's visual in at its top"
      part "cult-ui-hero-color-panel-fallback", "Under a canvas: the back colour and a soft chevron of the palette, " \
                                                "hidden once drawn"
      part "cult-ui-hero-color-panel-panels", "The fallback's chevron, a gradient of the palette"
      part "cult-ui-hero-color-panel-canvas", "The canvas the shader draws on"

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
      # palette and scale as custom properties where they are not that
      # visual's defaults (the fallback reads them).
      def visual_attributes(part)
        settings = part == :desktop ? desktop : mobile
        properties = []
        unless settings[:color_back] == MOBILE_SHADER[:color_back]
          properties << "--community-cult-ui-hero-color-panel-back: #{settings[:color_back]}"
        end
        unless (colors = palette(settings)) == PALETTE
          # A gradient needs two stops: one colour is given twice.
          properties << "--community-cult-ui-hero-color-panel-colors: #{(colors.one? ? colors * 2 : colors).join(", ")}"
        end
        unless settings[:scale].to_f == MOBILE_SHADER[:scale]
          properties << "--community-cult-ui-hero-color-panel-scale: #{settings[:scale].to_f}"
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

      def base_id = @base_id ||= poetry_instance_id("cult-ui-hero-color-panel")

      def symbolized(hash) = (hash || {}).to_h.transform_keys(&:to_sym)

      def desktop_colors_json = palette(desktop).to_json

      def mobile_colors_json = palette(mobile).to_json

      def desktop_back = desktop[:color_back].to_s

      def mobile_back = mobile[:color_back].to_s

      def desktop_speed = desktop[:speed].to_f

      def mobile_speed = mobile[:speed].to_f

      def desktop_params_json = params(desktop).to_json

      def mobile_params_json = params(mobile).to_json

      # The desktop pill's box, which the pill shows the middle of.
      def desktop_box_json = [ desktop[:width].to_i, desktop[:height].to_i ].to_json

      def palette(settings) = Array(settings[:colors]).map { _1.to_s.strip }

      # The shader's numbers, keyed by its uniforms' names; edges is a
      # switch.
      def params(settings)
        { density: settings[:density].to_f, angle1: settings[:angle1].to_f, angle2: settings[:angle2].to_f,
          length: settings[:length].to_f, edges: settings[:edges] ? true : false, blur: settings[:blur].to_f,
          fadeIn: settings[:fade_in].to_f, fadeOut: settings[:fade_out].to_f, gradient: settings[:gradient].to_f,
          scale: settings[:scale].to_f, rotation: settings[:rotation].to_f }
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
          errors.add(name, "scale: must be above 0") unless settings[:scale].to_f.positive?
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
