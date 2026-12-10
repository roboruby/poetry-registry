# frozen_string_literal: true

module Community
  module CultUiDitherImage
    # A figure that draws its image as a Bayer dither: the image is turned
    # to greyscale and pushed to high contrast, then a tiled 16 x 16 dot
    # matrix is blended over it, so the picture reads as one-bit dots at a
    # chosen cell size. The block is the caption, which sits outside the
    # filtered frame so its text stays crisp. With reveal: a clean copy of
    # the image is stacked over the dithered one and masked along a
    # direction, so the picture is clean at one side and dithered at the
    # other. It is all CSS with no JavaScript, and nothing changes after
    # the page loads.
    #
    # Adapted from cult-ui's dither-image (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui, and the dot
    # matrix and filter from dither-plugin 1.1.1 (MIT, Copyright (c) 2025
    # Florian Kiem), https://github.com/flornkm/dither-plugin. The original
    # is a set of parts a page arranges by hand; this one is one component
    # whose options set the same tuning.
    #
    # @example A dithered still with a caption
    #   <%= cult_ui_dither_image(src: image_path("still.jpg"), alt: "A harbour", size: :md, aspect_ratio: :square) { "Harbour at dusk" } %>
    #
    # @example Clean at the left, dithered at the right
    #   <%= cult_ui_dither_image(src: image_path("still.jpg"), alt: "", aspect_ratio: :square, rounded: false,
    #                            reveal: { direction: "r", from: 0, to: 65, class: "mx-auto size-56 rounded-xl" }) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_dither_image

      SIZES = %i[xs sm md lg xl 2xl].freeze
      RATIOS = { square: "1 / 1", video: "16 / 9", portrait: "3 / 4", wide: "21 / 9" }.freeze
      # Where the mask's gradient runs; the clean side is where it starts.
      DIRECTIONS = %w[r l t b tl-br tr-bl bl-tr br-tl radial].freeze

      AGENT_RULES = [
        "src: is required; alt: describes the picture (blank for decoration). The block is the caption, outside the filter.",
        "size: is the dot cell (:xs 8px, :sm 12px, :md 16px, :lg 20px by default, :xl 28px, :\"2xl\" 40px). " \
        "Give aspect_ratio: (:square, :video, :portrait, :wide, or any ratio) so the frame has a height to fill.",
        "grayscale: 0 keeps colour, contrast: below 120 softens the dots, opacity: fades them, blur: and brightness: tune the filter.",
        "reveal: { direction:, from:, to:, class: } masks a clean copy over the dither; class: sizes and rounds the stage."
      ].freeze

      option :src, :string, required: true, doc: "The image's address."
      option :alt, :string, default: "", doc: "The image's description; blank when it is decoration."
      option :size, :symbol, default: :lg, doc: "The dot cell: :xs 8px, :sm 12px, :md 16px, :lg 20px, :xl 28px or :\"2xl\" 40px."
      option :aspect_ratio, ActiveModel::Type::Value.new,
             doc: ":square, :video, :portrait, :wide, any aspect-ratio string (\"4 / 3\") or a number; none by default."
      option :grayscale, :float, doc: "0 (colour) to 1 (greyscale); 1 when unset."
      option :contrast, :float, doc: "The filter's contrast, unitless; 120 when unset, which crushes the picture to dots."
      option :brightness, :float, doc: "The filter's brightness, unitless; 1 when unset."
      option :blur, ActiveModel::Type::Value.new, doc: "A number (pixels) or any CSS length; 0 when unset."
      option :opacity, :float, doc: "The dot matrix's opacity, 0 to 1; 1 when unset."
      option :rounded, ActiveModel::Type::Value.new, default: true,
                                                   doc: "true is rounded-xl, false none, a string is the class to use."
      option :invert_on_dark, :boolean, default: false,
                                        doc: "Inverts the frame in the dark scheme so the dots flip, and inverts the image back."
      option :reveal, ActiveModel::Type::Value.new,
             doc: "A hash { direction:, from:, to:, class: } that stacks a masked clean copy over the dither; " \
                  "class: styles the stage that holds both."

      validates :size, inclusion: { in: SIZES }
      validate :reveal_direction_known

      part "cult-ui-dither-image", "The figure: the frame (or the stage) and the caption"
      part "cult-ui-dither-image-invert", "Wraps the frame when invert_on_dark: inverts it in the dark scheme"
      part "cult-ui-dither-image-frame", "The dithered surface: the filter, a black ground and the dot matrix over the image",
           states: { "data-size" => { condition: "always - size:", values: SIZES.map(&:to_s) } },
           vars: { "--cult-ui-dither-image-gray" => "grayscale:", "--cult-ui-dither-image-contrast" => "contrast:",
                   "--cult-ui-dither-image-bright" => "brightness:", "--cult-ui-dither-image-blur" => "blur:",
                   "--cult-ui-dither-image-opacity" => "opacity:" }
      part "cult-ui-dither-image-image", "The picture inside the frame"
      part "cult-ui-dither-image-stage", "With reveal: the box that stacks the frame and the clean copy"
      part "cult-ui-dither-image-overlay", "With reveal: the clean copy, masked along the direction",
           states: { "data-direction" => { condition: "with reveal:", values: DIRECTIONS } }
      part "cult-ui-dither-image-caption", "The caption, outside the filter"

      # Whether the frame and a clean copy are stacked.
      # @api private
      def stage? = reveal.present?

      # The frame's attributes: the options given as custom properties, and
      # the aspect ratio.
      # @api private
      def frame_attributes
        element_attributes(:frame, { "class" => css(:frame, class: rounded_class), "data-size" => size.to_s, "style" => frame_style })
      end

      # The picture's attributes. With an aspect ratio it fills the frame;
      # without, it sets the frame's height.
      # @api private
      def image_attributes
        fill = "absolute inset-0 size-full" if aspect_ratio.present?
        element_attributes(:image, { "src" => src, "alt" => alt.to_s, "decoding" => "async",
                                     "class" => css(:image, class: [ fill, ("dark:invert" if invert_on_dark) ]) })
      end

      # The clean copy over the dither, masked along the direction.
      # @api private
      def overlay_attributes
        from, to = [ reveal_value(:from, 0), reveal_value(:to, 65) ].minmax
        element_attributes(:overlay, { "src" => src, "alt" => "", "aria-hidden" => "true", "decoding" => "async",
                                       "data-direction" => reveal_direction,
                                       "style" => "--cult-ui-dither-image-from: #{from}%; --cult-ui-dither-image-to: #{to}%" })
      end

      # @api private
      def stage_attributes = element_attributes(:stage, { "class" => css(:stage, class: reveal_hash[:class]) })

      private

      def reveal_hash = reveal.respond_to?(:to_h) ? reveal.to_h.symbolize_keys : {}

      def reveal_direction = (reveal_hash[:direction] || "r").to_s

      def reveal_value(key, default) = Float(reveal_hash.fetch(key, default)).then { |v| v == v.to_i ? v.to_i : v }

      def reveal_direction_known
        return if reveal.blank? || DIRECTIONS.include?(reveal_direction)

        errors.add(:reveal, "direction must be one of #{DIRECTIONS.join(', ')}")
      end

      def rounded_class
        case rounded
        when true then "rounded-xl"
        when String then rounded
        end
      end

      def frame_style
        {
          "--cult-ui-dither-image-gray" => grayscale,
          "--cult-ui-dither-image-contrast" => contrast,
          "--cult-ui-dither-image-bright" => brightness,
          "--cult-ui-dither-image-blur" => (blur.is_a?(Numeric) ? "#{blur}px" : blur.presence),
          "--cult-ui-dither-image-opacity" => opacity,
          "aspect-ratio" => ratio_value
        }.compact.map { |name, value| "#{name}: #{value}" }.join("; ").presence
      end

      def ratio_value
        return if aspect_ratio.blank?

        RATIOS.fetch(aspect_ratio.to_s.to_sym) { aspect_ratio.to_s }
      end
    end
  end
end
