# frozen_string_literal: true

module Community
  module MagicuiMagicCard
    # A surface whose border lights up with a gradient where the pointer is,
    # with a soft glow beneath it (mode: :gradient), or a blurred orb of
    # colour that springs after the pointer (mode: :orb). The server renders
    # the resting card, a plain bordered surface; the controller writes the
    # pointer's position to custom properties and the item's css draws the
    # gradients from them. Fine pointers only; reduced motion leaves the
    # card at rest.
    #
    # Adapted from Magic UI's magic-card (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A sign-in form on a magic card
    #   <%= magicui_magic_card(class: "rounded-xl") do %>
    #     <%= poetry_card(class: "border-0 bg-transparent") { ... } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :magicui_magic_card

      MODES = %i[gradient orb].freeze

      AGENT_RULES = [
        "Colours take any CSS colour; the defaults follow the theme. Opacities are 0 to 1, sizes and blur pixels, glow_angle degrees.",
        "The effect is decoration: the card reads the same without it, so never put state or information in it."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-magic-card" do
            register
            value :mode, from: :mode_name
            value :glow_opacity, from: :glow_opacity
            value :size, from: :gradient_size
          end
        end
        on :orb do
          controller :"community--magicui-magic-card" do
            target :orb
          end
        end
      end

      option :mode, :symbol, default: :gradient, doc: "gradient: a glow under the pointer; orb: a blurred orb that springs after it."
      option :gradient_size, :integer, default: 200, doc: "The border gradient's and the glow's diameter in pixels."
      option :gradient_from, :string, default: "var(--chart-1)", doc: "The border gradient's inner colour, any CSS colour."
      option :gradient_to, :string, default: "var(--chart-4)", doc: "The border gradient's outer colour, any CSS colour."
      option :gradient_color, :string, default: "var(--muted)", doc: "The glow's colour in gradient mode, any CSS colour."
      option :gradient_opacity, :float, default: 0.8, doc: "The glow's opacity in gradient mode, 0 to 1."
      option :glow_from, :string, default: "var(--chart-1)", doc: "The orb's first colour, any CSS colour."
      option :glow_to, :string, default: "var(--chart-4)", doc: "The orb's second colour, any CSS colour."
      option :glow_angle, :integer, default: 90, doc: "The orb gradient's angle in degrees."
      option :glow_size, :integer, default: 420, doc: "The orb's diameter in pixels."
      option :glow_blur, :integer, default: 60, doc: "The orb's blur in pixels."
      option :glow_opacity, :float, default: 0.9, doc: "The orb's opacity while the pointer is over the card, 0 to 1."

      validates :mode, inclusion: { in: MODES }

      part "magicui-magic-card", "The root; its background draws the border gradient"
      part "magicui-magic-card-surface", "The surface inside the border"
      part "magicui-magic-card-glow", "The glow under the pointer (gradient mode)"
      part "magicui-magic-card-orb", "The blurred orb that follows the pointer (orb mode)"
      part "magicui-magic-card-content", "The card's content, above the effect"

      def mode_name = mode.to_s
      def orb? = mode == :orb

      def root_attributes
        off = "#{-gradient_size}px"
        vars = [
          "--magicui-magic-card-x: #{off}",
          "--magicui-magic-card-y: #{off}",
          "--magicui-magic-card-size: #{gradient_size}px",
          "--magicui-magic-card-from: #{gradient_from}",
          "--magicui-magic-card-to: #{gradient_to}"
        ]
        if orb?
          vars += [
            "--magicui-magic-card-glow-from: #{glow_from}",
            "--magicui-magic-card-glow-to: #{glow_to}",
            "--magicui-magic-card-glow-angle: #{glow_angle}deg",
            "--magicui-magic-card-glow-size: #{glow_size}px",
            "--magicui-magic-card-glow-blur: #{glow_blur}px"
          ]
        else
          vars += [
            "--magicui-magic-card-color: #{gradient_color}",
            "--magicui-magic-card-opacity: #{gradient_opacity}"
          ]
        end
        super("style" => vars.join("; "), "data-mode" => mode_name)
      end

      def orb_attributes
        { "data-slot" => "magicui-magic-card-orb", class: css(:orb), "aria-hidden" => "true",
          style: "--magicui-magic-card-orb-x: #{-gradient_size}px; --magicui-magic-card-orb-y: #{-gradient_size}px",
          **stimulus_attributes_for(:orb) }
      end
    end
  end
end
