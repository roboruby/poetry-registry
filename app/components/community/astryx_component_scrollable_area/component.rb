# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentScrollableArea
    # A native scroll viewport and the real content box inside it. The
    # viewport is the scroll container, named by label: as a group (or a
    # region), and a keyboard stop only while a requested axis scrolls and
    # nothing inside it takes focus itself. axis: names the logical axes
    # that may scroll (:block, :inline or :both), so a vertical writing mode
    # swaps them; :inline and :both give the content box max-content inline
    # sizing, with a 100% minimum. overscroll: :contain keeps a gesture at
    # an edge from carrying on to an ancestor, on the axes that scroll. A
    # fitting viewport clips, so a sticky label inside it passes to an outer
    # container; sticky_containment: :always keeps it the sticky boundary.
    # padding: and its logical variants pad the content box by a step of the
    # spacing scale and publish it as the container padding, so what bleeds
    # inside reaches the edges; full_bleed: lets the viewport itself escape
    # the padding of the container around it. A controller measures the
    # overflow and writes the stop, the scroll state and the clip.
    #
    # Adapted from Astryx's ScrollableArea (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/ScrollableArea/ScrollableArea.tsx at v0.7.22, its
    # behaviour from packages/core/src/hooks/useScrollableArea.ts. Its
    # width, height, max width and min height are runtime values: here they
    # are declarations in a <style> block carrying the page's Content
    # Security Policy nonce, built from numbers and checked lengths, scoped
    # by an attribute.
    #
    # @example A list that scrolls under a fixed height
    #   <%= astryx_component_scrollable_area(label: "Activity history", height: 300, padding: 4) do %>
    #     ...
    #   <% end %>
    # @example A rail of cards reaching the card's edges
    #   <%= astryx_component_scrollable_area(label: "Recent files", axis: :inline, full_bleed: true, padding_inline: 4, padding_block_end: 4) do %>
    #     ...
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_scrollable_area

      # The spacing scale's steps, for padding.
      STEPS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze
      AXES = %i[block inline both].freeze
      ROLES = %i[group region].freeze
      OVERSCROLLS = %i[allow contain].freeze
      CONTAINMENTS = %i[when_scrollable always].freeze
      # What a size may hold when it is a string: a length, a percentage, a
      # keyword or a function of them, never a rule's punctuation.
      SIZE_PATTERN = /\A[a-zA-Z0-9%.,+\-*\/() ]+\z/

      AGENT_RULES = [
        "label: is required: name what a keyboard user will scroll (\"Activity history\"). role: stays :group unless the area belongs in landmark navigation.",
        "Give the area a height (height: 300) or put it in a box that has one: without one it grows with its content and never scrolls.",
        "Pick axis: from intent: :block (default) for a list, :inline for a rail, :both for a board. Never put another overflow wrapper round it.",
        "Pad with padding:, padding_inline: and the other steps (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10), never on the children, so what bleeds inside reaches the edges. full_bleed: is for a viewport that reaches the container's edge.",
        "While it overflows the area is a tab stop even when it holds focusable controls, so the keyboard can scroll it before reaching them."
      ].freeze

      option :label, :string, doc: "The accessible name of the viewport: what a keyboard user will scroll. Required."
      option :axis, :symbol, default: :block, doc: "The logical axis or axes where scrolling is allowed: block, inline or both."
      option :role, :symbol, default: :group, doc: "group, or region for an area that belongs in landmark navigation."
      option :overscroll, :symbol, default: :allow, doc: "allow, or contain to stop a gesture at an edge of an axis that scrolls."
      option :width, ActiveModel::Type::Value.new, doc: "The viewport's width: a number is pixels, a string is a length (\"50%\")."
      option :height, ActiveModel::Type::Value.new, doc: "The viewport's height: a number is pixels, a string is a length."
      option :max_width, ActiveModel::Type::Value.new, doc: "The viewport's maximum width."
      option :min_height, ActiveModel::Type::Value.new, doc: "The viewport's minimum height."
      option :sticky_containment, :symbol, default: :when_scrollable,
                                           doc: "when_scrollable: a fitting viewport clips and passes sticky ownership outward; always: it stays the sticky boundary."
      option :padding, :float, default: 0, doc: "Content padding on every edge: a step of the spacing scale."
      option :padding_inline, :float, doc: "Padding on both inline edges, over padding."
      option :padding_inline_start, :float, doc: "Padding on the inline start edge, over the broader values."
      option :padding_inline_end, :float, doc: "Padding on the inline end edge, over the broader values."
      option :padding_block, :float, doc: "Padding on both block edges, over padding."
      option :padding_block_start, :float, doc: "Padding on the block start edge, over the broader values."
      option :padding_block_end, :float, doc: "Padding on the block end edge, over the broader values."
      option :full_bleed, :boolean, default: false, doc: "Lets the viewport escape the padding of the container around it."

      validates :label, presence: true
      validates :axis, inclusion: { in: AXES }
      validates :role, inclusion: { in: ROLES }
      validates :overscroll, inclusion: { in: OVERSCROLLS }
      validates :sticky_containment, inclusion: { in: CONTAINMENTS }
      validates :padding, :padding_inline, :padding_inline_start, :padding_inline_end,
                :padding_block, :padding_block_start, :padding_block_end,
                inclusion: { in: STEPS }, allow_nil: true

      use_stimulus do
        on :root do
          controller :"community--astryx-component-scrollable-area" do
            register
            value :axis, from: :axis
            value :sticky, from: :sticky_containment
            action :morphed, on: :"turbo:morph-element"
          end
        end
      end

      part "astryx-component-scrollable-area", "The viewport: the native scroll container, named by label:, a keyboard stop while it scrolls",
           states: {
             "data-axis" => { condition: "always", values: AXES.map(&:to_s) },
             "data-overscroll" => { condition: "always", values: OVERSCROLLS.map(&:to_s) },
             "data-sticky-containment" => { condition: "always", values: %w[when-scrollable always] },
             "data-full-bleed" => "set when full_bleed: is given",
             "data-fits" => "written by the controller while nothing overflows a requested axis and sticky_containment: is when_scrollable: the viewport clips",
             "data-scrolls-inline" => "written by the controller while the inline axis is requested and overflows",
             "data-scrolls-block" => "written by the controller while the block axis is requested and overflows",
             "data-astryx-component-scrollable-area-size" => "set when a size is given: the name its <style> block is scoped to"
           }
      part "astryx-component-scrollable-area-content", "The real content box inside the viewport, observed with it",
           states: { "data-astryx-component-scrollable-area-inset" => "set when padding is given: the name its <style> block is scoped to" },
           vars: {
             "--astryx-container-padding-inline-start" => "The content's inline start padding, published for what bleeds inside",
             "--astryx-container-padding-inline-end" => "The content's inline end padding",
             "--astryx-container-padding-block-start" => "The content's block start padding",
             "--astryx-container-padding-block-end" => "The content's block end padding"
           }

      # The viewport, holding the <style> blocks that carry its sizes and
      # its padding, then the content box.
      # @api private
      def call
        inner = element_tag(:div, content || "", **content_attributes)
        element_tag(:div, safe_join([ *style_blocks, inner ]), **root_attributes)
      end

      # The viewport's attributes: its name and role (always, as the
      # original's), its axis, overscroll and containment for the stylesheet.
      # @api private
      def root_attributes
        attrs = {
          "role" => role.to_s,
          "aria-label" => label,
          "data-axis" => axis.to_s,
          "data-overscroll" => overscroll.to_s,
          "data-sticky-containment" => sticky_containment.to_s.tr("_", "-"),
          "data-full-bleed" => ("" if full_bleed),
          "data-astryx-component-scrollable-area-size" => (size_scope if size_declarations.any?)
        }
        super(attrs.compact)
      end

      # The stimulus value for the axis.
      def axis_name = axis.to_s

      private

      def content_attributes
        attrs = { "data-slot" => "astryx-component-scrollable-area-content", "data-axis" => axis.to_s }
        attrs["data-astryx-component-scrollable-area-inset"] = inset_scope if inset_declarations.any?
        attrs
      end

      def style_blocks
        rules = []
        rules << "[data-astryx-component-scrollable-area-size=\"#{size_scope}\"] { #{size_declarations.join(" ")} }" if size_declarations.any?
        rules << "[data-astryx-component-scrollable-area-inset=\"#{inset_scope}\"] { #{inset_declarations.join(" ")} }" if inset_declarations.any?
        return [] if rules.empty?

        [ element_tag(:style, rules.join("\n").html_safe, nonce: style_nonce) ] # rubocop:disable Rails/OutputSafety -- built from numbers and checked lengths
      end

      # The four sizes the viewport takes, as declarations.
      def size_declarations
        @size_declarations ||= {
          "width" => width, "height" => height, "max-width" => max_width, "min-height" => min_height
        }.filter_map do |property, value|
          length = length_of(value, property)
          "#{property}: #{length};" if length
        end
      end

      def size_scope = @size_scope ||= Digest::SHA256.hexdigest(size_declarations.join)[0, 12]

      # The content's padding on each edge, from the broadest value to the
      # narrowest, as the original layers them; each edge is also the
      # container padding that bleeding children read.
      def inset_declarations
        @inset_declarations ||= edges.filter_map do |edge, value|
          next if value.nil? || value.zero?

          "--astryx-container-padding-#{edge}: calc(var(--spacing) * #{format_step(value)});"
        end
      end

      def inset_scope = @inset_scope ||= Digest::SHA256.hexdigest(inset_declarations.join)[0, 12]

      def edges
        {
          "inline-start" => first_step(padding_inline_start, padding_inline, padding),
          "inline-end" => first_step(padding_inline_end, padding_inline, padding),
          "block-start" => first_step(padding_block_start, padding_block, padding),
          "block-end" => first_step(padding_block_end, padding_block, padding)
        }
      end

      def first_step(*values) = values.find { !_1.nil? }

      def format_step(value) = value.to_s.delete_suffix(".0")

      # A size as CSS: a number is pixels, a string must be a plain length
      # or function of lengths; anything else is refused.
      def length_of(value, property)
        return if value.nil?
        return "#{value.to_s.delete_suffix(".0")}px" if value.is_a?(Numeric) && value.real? && value.to_f.finite? && !value.negative?
        return value.strip if value.is_a?(String) && value.strip.match?(SIZE_PATTERN) && !value.include?("url(")

        message = "astryx_component_scrollable_area #{property}: #{value.inspect[0, 40]} is not a number of pixels or a length"
        raise ArgumentError, message if strict_passthrough?

        log_misuse(message)
        nil
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no request or session to keep one in.
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
