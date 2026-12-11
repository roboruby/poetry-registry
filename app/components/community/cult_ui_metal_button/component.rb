# frozen_string_literal: true

module Community
  module CultUiMetalButton
    # Poetry's button ringed with animated liquid metal: a thin ring of
    # Paper's Liquid Metal shader round its edge (1 CSS pixel for the button
    # variant, 2 for circle), with a soft light that settles on the ring's
    # brightest point and drifts along it. The button keeps its variant's
    # fill and its own corners, a faint hairline edge and its focus ring;
    # the metal is drawn by a Stimulus controller into canvases inside the
    # button. Every metal button on the page shares one WebGL2 context. The
    # ring pauses off screen and in a hidden tab; paused: true and reduced
    # motion hold it on one frame, and the button takes clicks as ever.
    # Without WebGL2 the plain button shows, with its edge.
    #
    # A page control needs no script: a button with
    # data: { cult_ui_metal_button_for: "<id or group>", cult_ui_metal_button_preset: "gold" }
    # sets the preset on those metal buttons, and one with
    # cult_ui_metal_button_pause: "toggle" pauses and plays them.
    #
    # Adapted from cult-ui's metal-button (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui, and the
    # ring from metal-fx 2.0.11 (MIT, Copyright (c) 2026 Jakub Antalik),
    # https://github.com/Jakubantalik/metal-fx. The shader is Paper's
    # Liquid Metal from @paper-design/shaders 0.0.81 (Apache-2.0, Copyright
    # 2026 Paper), https://github.com/paper-design/shaders - powered by
    # Paper Shaders, https://shaders.paper.design.
    #
    # @example An outline button with a gold ring
    #   <%= cult_ui_metal_button(variant: :outline, preset: :gold) { "Continue" } %>
    # @example An icon button (circle ring), and a page control that pauses it
    #   <%= cult_ui_metal_button(id: "send-metal", size: :"icon-sm", variant: :secondary, label: "Send") do %>
    #     <%= poetry_icon(name: :send, class: "size-3.5") %>
    #   <% end %>
    #   <%= poetry_button(variant: :outline, size: :sm, "aria-pressed": "true",
    #                     data: { cult_ui_metal_button_for: "send-metal", cult_ui_metal_button_pause: "toggle" }) { "Pause metal" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_metal_button

      PRESETS = %i[chromatic silver gold].freeze
      THEMES = %i[auto dark light].freeze
      METAL_VARIANTS = %i[button circle].freeze
      SURFACES = %i[default destructive outline secondary ghost link].freeze
      # The caller's attributes the wrapper keeps; every other one rides on
      # the button.
      WRAPPER_KEYS = %w[id class style].freeze

      AGENT_RULES = [
        "The block is the button's content; an icon size (size: :\"icon-sm\") needs label: and takes the circle ring.",
        "Change the preset or pause the metal with page controls (data: { cult_ui_metal_button_for: id or group, " \
        "cult_ui_metal_button_preset: \"gold\" } or cult_ui_metal_button_pause: \"toggle\"), never by re-rendering it.",
        "variant:, size:, type:, href:, disabled:, label: and every other keyword (data:, aria:, title:) go to the " \
        "button; id:, class: and style: go to the wrapper; button_class: adds classes to the button."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-metal-button" do
            register
            value :preset, from: :preset_name
            value :theme, from: :theme_name
            value :strength, from: :strength_value
            value :paused, true, if: :paused
            value :metal_variant, from: :resolved_metal_variant
            value :glow, false, if: :disable_glow
            value :radius, from: :border_radius, if: :border_radius
            value :scale, from: :scale_value
            value :shader_scale, from: :shader_scale, if: :shader_scale
            value :ring_width, from: :ring_css_px, if: :ring_css_px
          end
        end
        on :ring do
          controller(:"community--cult-ui-metal-button") { target :ring }
        end
        on :glow_canvas do
          controller(:"community--cult-ui-metal-button") { target :glow }
        end
      end

      option :variant, :symbol, default: :default,
                                doc: "Poetry's button variant; its fill is the face inside the ring."
      option :size, :symbol, default: :default, doc: "Poetry's button size; the icon sizes need label:."
      option :metal_variant, :symbol,
             doc: ":button (a 1px ring, shader scale 1.6) or :circle (2px, 1.3, fully rounded); " \
                  "icon sizes take :circle, others :button."
      option :preset, :symbol, default: :chromatic, doc: "The metal: :chromatic, :silver or :gold."
      option :theme, :symbol, default: :auto,
                              doc: "Which tuning of the preset, and the edge's and glow's look; :auto follows the dark class."
      option :strength, :float, default: 0.9, doc: "The ring's and the glow's strength, 0 to 1."
      option :paused, :boolean, default: false, doc: "Holds the ring on one frame; the button stays clickable."
      option :disable_glow, :boolean, default: false, doc: "Leaves the soft light along the ring out."
      option :border_radius, :float, doc: "The corner radius in CSS pixels, for the button and the ring (the button's own when unset)."
      option :scale, :float, default: 1.0, doc: "Scales the ring's width, the shader's scale and the glow."
      option :shader_scale, :float, doc: "The shader's scale on the ring (the variant's times scale when unset)."
      option :ring_css_px, :float, doc: "The ring's width in CSS pixels (the variant's times scale when unset)."
      option :group, :string,
             doc: "Words a page control may name this button by (data-cult-ui-metal-button-for), space-separated."
      option :button_class, :string, doc: "Classes for the button."
      option :type, :symbol, default: :button, doc: "The native button type."
      option :href, :string, doc: "Renders the button as a link to this address."
      option :disabled, :boolean, default: false, doc: "Disables the button."
      option :label, :string, doc: "The accessible name, for a button whose content is not text."

      validates :preset, inclusion: { in: PRESETS }
      validates :theme, inclusion: { in: THEMES }
      validates :metal_variant, inclusion: { in: METAL_VARIANTS }, allow_nil: true
      validates :strength, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

      part "cult-ui-metal-button", "The wrapper: the metal's state, and what page controls name",
           states: {
             "data-preset" => { condition: "always - preset:, then each page control", values: PRESETS.map(&:to_s) },
             "data-theme" => { condition: "always - theme:", values: THEMES.map(&:to_s) },
             "data-metal-variant" => { condition: "always - metal_variant:", values: METAL_VARIANTS.map(&:to_s) },
             "data-paused" => { condition: "while the ring stands still (paused:, a page control, or reduced motion)" },
             "data-ready" => { condition: "once the ring is drawn" }
           }
      part "cult-ui-metal-button-ring", "The ring's canvas, inside the button"
      part "cult-ui-metal-button-inner", "The circle variant's outer hairline in the dark scheme"
      part "cult-ui-metal-button-sheen", "A faint inner shade over the face"
      part "cult-ui-metal-button-glow", "The glow's frame: its opacity and blend"
      part "cult-ui-metal-button-glow-canvas", "The glow's canvas, placed round the button by the controller"
      part "cult-ui-metal-button-edge", "The hairline edge over the ring"

      # The wrapper: the metal's state and group, and the caller's id, class
      # and style. Every other keyword rides on the button.
      def root_attributes
        passed = @html_attributes.to_attributes.keys.map(&:to_s) - WRAPPER_KEYS
        super({
          "data-preset" => preset_name,
          "data-theme" => theme_name,
          "data-metal-variant" => resolved_metal_variant,
          "data-paused" => ("true" if paused),
          "data-cult-ui-metal-button-group" => group.presence
        }.compact).except(*passed)
      end

      private

      def preset_name = preset.to_s

      def theme_name = theme.to_s

      def strength_value = strength.to_f.clamp(0.0, 1.0)

      def scale_value = scale.to_f.positive? ? scale.to_f : 1.0

      def icon_size? = size.to_s.start_with?("icon")

      # The ring's variant: the one asked for, else circle for an icon size.
      def resolved_metal_variant
        (metal_variant || (icon_size? ? :circle : :button)).to_s
      end

      def surface
        SURFACES.include?(variant.to_sym) ? variant.to_sym : :default
      end

      def button_options
        extras = @html_attributes.to_attributes.except(*WRAPPER_KEYS).symbolize_keys
        extras.merge(
          variant: variant, size: size, type: type, href: href.presence, disabled: disabled, label: label.presence,
          class: classnames(css(:button), css(:"surface_#{surface}"), (css(:button_icon) if icon_size?),
                            (css(:button_circle) if resolved_metal_variant == "circle"), button_class)
        )
      end
    end
  end
end
