# frozen_string_literal: true

module Community
  module ReuiIconStack
    # A small isometric illustration: three stacked sheets with a soft
    # shadow under them, and the block placed over the front sheet (an icon,
    # a badge, any content). The picture is decorative and hidden from
    # assistive technology; the block is not drawn when it is empty.
    #
    # The sheets are drawn in the text colour, so the stack takes its colour
    # from a text class (text-primary, text-success) and its size from
    # height and width classes (h-28 w-24), both through class:. The
    # block's centre is two custom properties on the root,
    # --icon-stack-content-x (71%) and --icon-stack-content-y (58%): set
    # them with arbitrary-property classes in class:, such as
    # [--icon-stack-content-x:65%].
    #
    # Adapted from ReUI's icon-stack (MIT, Copyright (c) 2025 Keenthemes
    # Inc), https://github.com/keenthemes/reui. The original writes the
    # two properties inline; here they are classes on the root, so a strict
    # content security policy allows them.
    #
    # @example An icon over the stack, in the primary colour
    #   <%= reui_icon_stack(class: "text-primary") { poetry_icon(name: :inbox, class: "size-5 text-primary") } %>
    # @example A larger stack with the icon moved up
    #   <%= reui_icon_stack(class: "h-28 w-24 [--icon-stack-content-y:52%]") { poetry_icon(name: :layers, class: "size-6") } %>
    class Component < Poetry::Core::Component
      helper :reui_icon_stack

      # The three sheets, back to front: opacity, offset and whether it is
      # the front one (its outline is a little stronger).
      SHEETS = [
        { opacity: "0.4", x: 0, y: 0, active: false },
        { opacity: "0.6", x: 13.65, y: 6.04, active: false },
        { opacity: "0.8", x: 27.32, y: 12.08, active: true }
      ].freeze

      # A sheet's two faces: the left one and the right one.
      LEFT_FACE = "M42.2538 2.046C41.4408 1.6325 40.3965 1.6677 39.2612 2.2424L7.9616 18.1934C5.3895 19.5039 3.301 " \
                  "23.1064 3.301 26.2322V64.3226C3.301 66.0677 3.9458 67.2943 4.962 67.8199L1.8363 66.229C0.8201 " \
                  "65.7104 0.1753 64.4771 0.1753 62.732V24.6412C0.1753 21.5085 2.2638 17.913 4.8359 16.6024L36.1355 " \
                  "0.6515C37.2778 0.0698 38.322 0.0416 39.128 0.4551L42.2538 2.046Z"
      RIGHT_FACE = "M42.2545 2.0456C43.2707 2.5643 43.9155 3.7979 43.9155 5.543V43.6337C43.9155 46.7665 41.827 " \
                   "50.3616 39.2549 51.6722L7.9554 67.6235C6.813 68.2052 5.7687 68.2331 4.9628 67.8196C3.9465 67.301 " \
                   "3.3018 66.0673 3.3018 64.3222V26.2318C3.3018 23.0991 5.3903 19.5036 7.9624 18.193L39.2619 " \
                   "2.2421C40.4043 1.6604 41.4486 1.6321 42.2545 2.0456Z"

      AGENT_RULES = [
        "The block is the content drawn over the front sheet, usually a poetry_icon with a size- class; " \
        "without a block only the stack is drawn.",
        "Colour comes from a text class in class: (text-primary); size from h- and w- classes (h-28 w-24).",
        "Move the content with [--icon-stack-content-x:65%] and [--icon-stack-content-y:52%] in class:.",
        "The stack is decorative (aria-hidden): put the meaning in the text beside it."
      ].freeze

      part "reui-icon-stack", "The root: the stack's box, positioning the content over the front sheet"
      part "reui-icon-stack-layer", "One face of a sheet, filled with the page background and outlined in the text colour"
      part "reui-icon-stack-content", "The block, centred over the front sheet, skewed to lie on it"

      def root_attributes
        super({ "aria-hidden" => "true" })
      end

      private

      def content? = content.present?

      def shadow_attributes
        element_attributes(:shadow, { "cx" => "36", "cy" => "76", "rx" => "30", "ry" => "7", "fill" => "currentColor",
                                      "fill-opacity" => "0.055" })
      end

      def sheet_attributes(sheet)
        { "opacity" => sheet[:opacity], "transform" => "translate(#{sheet[:x]} #{sheet[:y]})" }
      end

      # One face of a sheet; the left one's outline is a little fainter.
      def face_attributes(path, sheet, left:)
        opacity = sheet[:active] ? (left ? "0.3" : "0.35") : (left ? "0.2" : "0.25")
        element_attributes(:layer, { "d" => path, "stroke" => "currentColor", "stroke-opacity" => opacity,
                                     "stroke-width" => "0.5", "stroke-linecap" => "round", "stroke-linejoin" => "round",
                                     "data-slot" => "reui-icon-stack-layer" })
      end
    end
  end
end
