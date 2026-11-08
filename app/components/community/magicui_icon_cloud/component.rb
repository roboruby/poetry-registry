# frozen_string_literal: true

module Community
  module MagicuiIconCloud
    # A sphere of icons that turns in 3D: the items sit on a Fibonacci
    # sphere, nearer ones larger and brighter, and the whole cloud turns
    # toward the pointer, faster the farther it is from the center. A drag
    # turns it by hand, a click on an icon brings that icon to the front,
    # and the arrow keys turn it from the keyboard. The server renders the
    # sphere at rest, every item placed; a Stimulus controller turns it,
    # paused off screen and in hidden tabs. Under reduced motion it never
    # turns on its own, though a drag, a click and the keys still move it.
    # The button in the corner pauses and resumes the turning.
    #
    # Adapted from Magic UI's icon-cloud (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original draws on a
    # canvas; here each item is an element, so icons keep the theme's
    # colours and images are ordinary <img> tags.
    #
    # @example Logos from image URLs
    #   <%= magicui_icon_cloud(images: %w[react nodedotjs docker].map { "https://cdn.simpleicons.org/#{_1}/#{_1}" }) %>
    # @example Lucide icons
    #   <%= magicui_icon_cloud do |cloud| %>
    #     <% cloud.with_icon { poetry_icon(name: :rocket) } %>
    #     <% cloud.with_icon { poetry_icon(name: :database) } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :magicui_icon_cloud

      # The original's canvas, in pixels: the sphere's radius and an icon's
      # size against it, scaled here to the stage's width.
      STAGE = 400.0
      RADIUS = 100.0
      ICON = 40.0
      PLACEHOLDERS = 20

      AGENT_RULES = [
        "Pass images: (URLs, drawn round) or with_icon blocks (any markup, such as poetry_icon), not both; " \
        "with neither it shows 20 numbered circles.",
        "The cloud is a picture: give it label: or name the tools in text beside it."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-icon-cloud" do
            register
          end
        end
        on :stage do
          controller :"community--magicui-icon-cloud" do
            target :stage
            action :press, on: :pointerdown
            action :move, on: :pointermove
            action :release, on: :pointerup
            action :release, on: :pointercancel
            action :leave, on: :pointerleave
            action :turn, on: :keydown
          end
        end
        on :item do
          controller(:"community--magicui-icon-cloud") { target :item }
        end
        on :toggle do
          controller :"community--magicui-icon-cloud" do
            target :toggle
            action :toggle, on: :click
          end
        end
      end

      renders_many :icons,
                   doc: "One item on the sphere: an icon or a logo, as the block. Use these or images:, not both.",
                   renders: lambda { |&block|
                     raise ArgumentError, "MagicuiIconCloud with_icon requires a content block" unless block

                     icon_blocks << block
                     nil
                   }

      option :images, ActiveModel::Type::Value.new, default: [], doc: "Image URLs, each drawn in a circle on the sphere."
      option :show_control, :boolean, default: true, doc: "Shows the pause and play button in the top right corner."
      option :label, :string, doc: "What the cloud shows, for a screen reader; defaults to \"Interactive 3D Icon Cloud\"."

      part "magicui-icon-cloud", "The root, holding the stage and the button"
      part "magicui-icon-cloud-stage", "The square the sphere turns in; it takes the drag, the click and the arrow keys"
      part "magicui-icon-cloud-item", "One item on the sphere, placed by translate, scale and opacity"
      part "magicui-icon-cloud-toggle", "The pause and play button"

      # Rejects images: and icons together.
      # @api private
      def before_render
        return unless icons? && Array(images).any?

        raise ArgumentError, "MagicuiIconCloud takes images: or with_icon, not both"
      end

      private

      def icon_blocks
        @icon_blocks ||= []
      end

      def kind
        return :icons if icon_blocks.any?
        return :images if Array(images).any?

        :placeholders
      end

      def count
        { icons: icon_blocks.size, images: Array(images).size, placeholders: PLACEHOLDERS }.fetch(kind)
      end

      def stage_attributes
        element_attributes(:stage, { "role" => "img", "tabindex" => "0",
                                     "aria-label" => label.presence || t("community.magicui_icon_cloud.label",
                                                                         default: "Interactive 3D Icon Cloud") })
      end

      # Each item at rest on the Fibonacci sphere, as the original places it,
      # with the original's depth scale and opacity. The sphere's coordinates
      # go to the controller as data, so it turns from the same points.
      def points
        @points ||= begin
          offset = 2.0 / count
          increment = Math::PI * (3 - Math.sqrt(5))
          Array.new(count) do |index|
            y = (index * offset) - 1 + (offset / 2)
            r = Math.sqrt(1 - (y * y))
            phi = index * increment
            [ Math.cos(phi) * r * RADIUS, y * RADIUS, Math.sin(phi) * r * RADIUS ]
          end
        end
      end

      def item_attributes(index)
        x, y, z = points[index]
        scale = (z + 200) / 300
        opacity = ((z + 150) / 200).clamp(0.2, 1)
        style = "translate: #{pct(x)} #{pct(y)}; scale: #{num(scale)}; opacity: #{num(opacity)}"
        element_attributes(:item, { "style" => style, "aria-hidden" => "true",
                                    "data-point" => [ x, y, z ].map { num(_1) }.join(" ") })
      end

      def item_content(index)
        case kind
        when :icons then capture(&icon_blocks[index])
        when :images
          tag.img(src: Array(images)[index], alt: "", draggable: "false", loading: "eager", class: css(:image))
        else tag.span((index + 1).to_s, class: css(:number))
        end
      end

      # A sphere coordinate as a translate percentage of the item's own size.
      def pct(value) = "#{num(value / ICON * 100)}%"

      def num(value) = format("%g", value.round(4))
    end
  end
end
