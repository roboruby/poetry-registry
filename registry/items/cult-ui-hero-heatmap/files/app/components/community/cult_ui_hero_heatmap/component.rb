# frozen_string_literal: true

module Community
  module CultUiHeroHeatmap
    # A split hero for a product page: a heading in two lines, a paragraph,
    # a call to action and a row of tech-stack badges on one side, and on
    # the other a tall pill in which Paper's Heatmap shader makes an image
    # glow, its dark shapes lit from within in a heat palette while bands
    # of heat sweep over it. Below the desktop breakpoint the pill gives
    # way to a wide glow behind the bottom of the hero, faded into the page
    # at its top.
    #
    # The server renders the text, the button and the badges. Each visual
    # holds a canvas over a fallback, the plain image on the shader's back
    # colour. A Stimulus controller on the visual the breakpoint shows
    # blurs the image the way the shader reads it, draws the shader in
    # WebGL2 and hides the fallback, and runs its clock while the visual is
    # on screen, the tab is visible and motion is not reduced (one still
    # frame then). The hidden visual holds no WebGL context.
    #
    # The shader's settings merge as the original's do: each visual's own
    # defaults, then the options given at the root (width:, scale: ...),
    # then desktop_shader: or mobile_shader:. The phone's visual always
    # fills its box, so width: and height: reach only the desktop pill.
    #
    # Adapted from cult-ui's hero-heatmap (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Its shader
    # is Paper's Heatmap, from @paper-design/shaders 0.0.81 (Apache-2.0,
    # Copyright 2026 Paper), https://github.com/paper-design/shaders,
    # powered by Paper Shaders. The original's composable parts (heading,
    # description, actions, badges, the two visuals) are this component's
    # options and its description block.
    #
    # @example The original's hero, with its own icon
    #   <%= cult_ui_hero_heatmap(image: image_url("logo.svg")) %>
    # @example Its words and its button, the pill tuned
    #   <%= cult_ui_hero_heatmap(image: image_url("logo.svg"), sr_title: "Acme", title: "Cursor for",
    #                            subtitle: "Marketing", description: "Draft, review and ship campaigns.",
    #                            cta: { label: "Start free", href: "/signup", target: nil, rel: nil },
    #                            tech_stack: [ { name: "Rails", version: "v8" } ],
    #                            desktop_shader: { scale: 0.8, speed: 0.7 }) %>
    # @example Markup in the paragraph
    #   <%= cult_ui_hero_heatmap(image: image_url("logo.svg")) do |hero| %>
    #     <% hero.with_description do %>Built with <span class="font-medium">Rails</span>.<% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_hero_heatmap

      # The original's heat ramp, from deep blue through green and yellow to pink.
      PALETTE = %w[#112069 #1f3ca3 #367c66 #adfa1e #ffe77a #ff9a1f #ed40b3].freeze
      # The desktop pill's shader: a 1280 by 720 box centred in the pill,
      # on black.
      DESKTOP_SHADER = { width: 1280, height: 720, colors: PALETTE, color_back: "#000000", contour: 0.5, angle: 0,
                         noise: 0, inner_glow: 0.5, outer_glow: 0.5, speed: 1, scale: 0.55 }.freeze
      # The phone's visual: the shader fills its box, on nothing.
      MOBILE_SHADER = { colors: PALETTE, color_back: "#00000000", contour: 0.5, angle: 0, noise: 0, inner_glow: 0.4,
                        outer_glow: 0.35, speed: 0.85, scale: 0.68 }.freeze
      # The shader's settings an option at the root or a visual's hash may give.
      SHADER_KEYS = %i[width height image colors color_back contour angle noise inner_glow outer_glow speed scale].freeze
      # The call to action the original shows.
      CTA = { label: "Check it out today", href: "https://aisdkagents.com", target: "_blank",
              rel: "noopener noreferrer" }.freeze
      TECH_STACK = [ { name: "Next.js", version: "v16", logo: :nextjs }.freeze,
                     { name: "AI SDK", version: "v6", logo: :ai_sdk }.freeze ].freeze
      # The logos a badge can draw, as the original draws them inline.
      LOGOS = %i[nextjs ai_sdk].freeze
      # The most colours the shader mixes.
      MAX_COLORS = 10
      # A colour is a CSS colour or a var() of one: words, digits, #, and the
      # punctuation of a colour function.
      COLOR = %r{\A[#\w\s().,%+\-/]+\z}

      AGENT_RULES = [
        "A split hero: image: (required) is the picture the shader lights, a dark logo on a light or clear " \
        "ground, and it must answer CORS for the shader to read it (an asset of the app's own does).",
        "Words: sr_title:, title:, subtitle:, description: (or a with_description block for markup); show_cta: " \
        "and cta: { label:, href:, target:, rel: } over the original's; show_badges: and tech_stack: " \
        "[{ name:, version:, logo: :nextjs or :ai_sdk }].",
        "The shader's settings (width, height, image, colors, color_back, contour, angle, noise, inner_glow, " \
        "outer_glow, speed, scale) go at the root for both visuals, or in desktop_shader: / mobile_shader: for " \
        "one; each visual's own defaults come first. width: and height: size only the desktop pill's box."
      ].freeze

      use_stimulus do
        on :desktop do
          controller :"community--cult-ui-hero-heatmap" do
            register
            value :image, from: :desktop_image
            value :colors, from: :desktop_colors_json
            value :back, from: :desktop_back
            value :speed, from: :desktop_speed
            value :params, from: :desktop_params_json
            value :box, from: :desktop_box_json
          end
        end
        on :mobile do
          controller :"community--cult-ui-hero-heatmap" do
            register
            value :image, from: :mobile_image
            value :colors, from: :mobile_colors_json
            value :back, from: :mobile_back
            value :speed, from: :mobile_speed
            value :params, from: :mobile_params_json
          end
        end
        on :canvas do
          controller(:"community--cult-ui-hero-heatmap") { target :canvas }
        end
      end

      option :image, :string, required: true,
                              doc: "The picture the shader lights, best a dark logo on a light or clear ground; it must " \
                                   "answer CORS for the shader to read it, and shows plain until then."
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
      option :width, :integer, doc: "The width of the desktop shader's box in pixels (1280), never more than the pill."
      option :height, :integer, doc: "The height of the desktop shader's box in pixels (720), centred on the pill."
      option :colors, ActiveModel::Type::Value.new, doc: "The heat palette, one to ten CSS colours from cold to hot."
      option :color_back, :string, doc: "The colour round the image: black on the desktop pill, clear on the phone."
      option :contour, :float, doc: "How bright the image's own edges glow, 0 to 1 (0.5)."
      option :angle, :float, doc: "The direction the heat sweeps, in degrees (0)."
      option :noise, :float, doc: "Grain over the heat, 0 to 1 (0)."
      option :inner_glow, :float, doc: "How far the heat fills the image's shapes, 0 to 1."
      option :outer_glow, :float, doc: "How far the heat spills round the image, 0 to 1."
      option :speed, :float, doc: "How fast the heat moves: 1 on the desktop pill, 0.85 on the phone; 0 holds it."
      option :scale, :float, doc: "The image's size in its box: 0.55 on the desktop pill, 0.68 on the phone."
      option :desktop_shader, ActiveModel::Type::Value.new, default: {}.freeze,
                                                            doc: "The desktop pill's settings, over the root's."
      option :mobile_shader, ActiveModel::Type::Value.new, default: {}.freeze,
                                                           doc: "The phone's visual's settings, over the root's."

      validate :known_values

      part "cult-ui-hero-heatmap", "The section: the copy above, the phone's visual behind it (isolate)"
      part "cult-ui-hero-heatmap-container", "The grid: one column, then the copy beside the pill from lg: up"
      part "cult-ui-hero-heatmap-content", "The copy's column"
      part "cult-ui-hero-heatmap-heading-wrap", "The heading's box"
      part "cult-ui-hero-heatmap-heading", "The visible heading: title:, a break, subtitle:"
      part "cult-ui-hero-heatmap-description-wrap", "The paragraph's box"
      part "cult-ui-hero-heatmap-description", "The paragraph"
      part "cult-ui-hero-heatmap-cta-wrap", "The call to action's row"
      part "cult-ui-hero-heatmap-cta", "The box round Poetry's button"
      part "cult-ui-hero-heatmap-badges-wrap", "The badges' row, shown from lg: up"
      part "cult-ui-hero-heatmap-badges", "The badges, Poetry's outline badge wearing the original's card look"
      part "cult-ui-hero-heatmap-badge-icon", "A badge's logo"
      part "cult-ui-hero-heatmap-visual", "The desktop pill's column, shown from lg: up"
      part "cult-ui-hero-heatmap-desktop", "The pill; data-drawn once the shader has drawn"
      part "cult-ui-hero-heatmap-mobile", "The phone's visual behind the hero's foot, hidden from lg: up; " \
                                          "data-drawn once the shader has drawn"
      part "cult-ui-hero-heatmap-fade", "The page's background fading the phone's visual in at its top"
      part "cult-ui-hero-heatmap-fallback", "Under a canvas: the back colour and the plain image, hidden once drawn"
      part "cult-ui-hero-heatmap-image", "The plain image in the fallback"
      part "cult-ui-hero-heatmap-canvas", "The canvas the shader draws on"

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
        properties << "--community-cult-ui-hero-heatmap-back: #{settings[:color_back]}" unless settings[:color_back] == defaults[:color_back]
        properties << "--community-cult-ui-hero-heatmap-scale: #{settings[:scale].to_f}" unless settings[:scale].to_f == defaults[:scale].to_f
        attrs = { "aria-hidden" => "true" }
        attrs["style"] = properties.join("; ") if properties.any?
        element_attributes(part, attrs)
      end

      # The desktop pill's settings: its defaults, the root's, then desktop_shader:.
      def desktop = @desktop ||= DESKTOP_SHADER.merge(root_shader, symbolized(desktop_shader))

      # The phone's settings: its defaults, the root's, then mobile_shader:.
      def mobile = @mobile ||= MOBILE_SHADER.merge(root_shader, symbolized(mobile_shader))

      private

      def base_id = @base_id ||= poetry_instance_id("cult-ui-hero-heatmap")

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

      # The shader's numbers, keyed by its uniforms' names.
      def params(settings)
        { contour: settings[:contour].to_f, angle: settings[:angle].to_f, noise: settings[:noise].to_f,
          innerGlow: settings[:inner_glow].to_f, outerGlow: settings[:outer_glow].to_f, scale: settings[:scale].to_f }
      end

      def known_values
        { desktop_shader: desktop_shader, mobile_shader: mobile_shader }.each do |name, hash|
          unknown = symbolized(hash).keys - SHADER_KEYS
          errors.add(name, "takes #{SHADER_KEYS.join(", ")}, not #{unknown.join(", ")}") if unknown.any?
        end
        { desktop: desktop, mobile: mobile }.each do |name, settings|
          errors.add(:image, "is blank for the #{name} visual") if settings[:image].to_s.strip.empty?
          colors = palette(settings)
          errors.add(:colors, "takes one to #{MAX_COLORS} colours") unless (1..MAX_COLORS).cover?(colors.size)
          bad = (colors + [ settings[:color_back].to_s ]).reject { _1.match?(COLOR) }
          errors.add(:colors, "#{bad.first.inspect} is not a CSS colour") if bad.any?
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
