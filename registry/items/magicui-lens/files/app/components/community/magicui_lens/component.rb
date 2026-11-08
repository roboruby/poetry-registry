# frozen_string_literal: true

module Community
  module MagicuiLens
    # A magnifying lens over an image, a video or any content: a circle that
    # follows the pointer and shows the content beneath it zoomed. The
    # content renders twice, once as is and once scaled inside a layer
    # masked to the circle. static: pins the lens at position:, and
    # default_position: keeps it showing there until the pointer takes it.
    # Focus shows the lens too; the arrow keys move it and Escape hides it.
    #
    # Adapted from Magic UI's lens (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example An image with a lens
    #   <%= magicui_lens(zoom_factor: 2, lens_size: 150) { image_tag(photo.url, alt: photo.alt) } %>
    class Component < Poetry::Core::Component
      helper :magicui_lens

      AGENT_RULES = [
        "zoom_factor: is 1 or more; lens_size: is the circle's diameter in pixels.",
        "position: and default_position: are hashes of pixel offsets from the top left, { x: 150, y: 150 }."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-lens" do
            register
            value :static, from: :static
            value :default_x, from: :default_x
            value :default_y, from: :default_y
            value :has_default, from: :default?
            action :enter, on: :pointerenter
            action :move, on: :pointermove
            action :leave, on: :pointerleave
            action :focused, on: :focus
            action :leave, on: :blur
            action :key, on: :keydown
          end
        end
      end

      option :zoom_factor, :float, default: 1.3, doc: "How much the lens magnifies, 1 or more."
      option :lens_size, :integer, default: 170, doc: "The lens's diameter in pixels."
      option :static, :boolean, default: false, doc: "Pins the lens at position: and ignores the pointer."
      option :position, ActiveModel::Type::Value.new, doc: "Where a static lens sits, { x:, y: } in pixels."
      option :default_position, ActiveModel::Type::Value.new, doc: "Where the lens rests while the pointer is away, { x:, y: } in pixels."
      option :duration, :integer, default: 100, doc: "How long the lens takes to appear, in milliseconds."
      option :aria_label, :string, doc: "The region's accessible name; Zoom Area by default."

      validates :zoom_factor, numericality: { greater_than_or_equal_to: 1 }
      validates :lens_size, numericality: { greater_than_or_equal_to: 0 }

      part "magicui-lens", "The focusable region holding the content and the lens"
      part "magicui-lens-layer", "The zoomed copy, masked to the circle"

      def root_attributes
        vars = [
          "--magicui-lens-x: #{point[:x]}px",
          "--magicui-lens-y: #{point[:y]}px",
          "--magicui-lens-r: #{lens_size / 2.0}px",
          "--magicui-lens-zoom: #{zoom_factor}",
          "--magicui-lens-duration: #{duration}ms"
        ]
        super(
          "style" => vars.join("; "), role: "region", tabindex: 0,
          "aria-label" => aria_label.presence || t("community.magicui_lens.label", default: "Zoom Area"),
          "data-active" => (shown? ? "" : nil)
        )
      end

      def default? = default_position.present?
      def default_x = coordinate(default_position, :x)
      def default_y = coordinate(default_position, :y)

      private

      def shown? = static || default?

      # The lens's first position: static's, else the resting one, else the corner.
      def point
        source = static ? position : default_position
        { x: coordinate(source, :x), y: coordinate(source, :y) }
      end

      def coordinate(hash, key)
        return 0 unless hash.respond_to?(:[])

        (hash[key] || hash[key.to_s]).to_f.round(2).to_s.sub(/\.0\z/, "")
      end
    end
  end
end
