# frozen_string_literal: true

module Community
  module MagicuiNoiseTexture
    # A grain overlay: one SVG whose rect is filled by a fractal-noise
    # filter, desaturated and scaled in contrast. It fills its positioned
    # parent and never takes pointer events.
    #
    # Adapted from Magic UI's noise-texture (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Grain over a card
    #   <div class="relative"><%= magicui_noise_texture %>Content</div>
    class Component < Poetry::Core::Component
      helper :magicui_noise_texture

      AGENT_RULES = [
        "Place inside a relatively positioned parent; the texture covers it. Give content above it a higher z-index."
      ].freeze

      option :frequency, :float, default: 0.4, doc: "baseFrequency of the turbulence; higher is finer grain."
      option :octaves, :integer, default: 6, doc: "Octaves of the turbulence; more adds small-scale detail."
      option :slope, :float, default: 0.15, doc: "Linear slope per channel after desaturation; sets contrast."
      option :noise_opacity, :float, default: 0.6, doc: "Opacity of the noise rect."

      part "magicui-noise-texture", "The overlay svg"

      private

      def filter_id = @filter_id ||= poetry_instance_id("magicui-noise-texture")
    end
  end
end
