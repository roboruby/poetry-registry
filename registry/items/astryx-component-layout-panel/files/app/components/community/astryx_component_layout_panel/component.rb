# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentLayoutPanel
    # A side panel of an Astryx layout: the part that sits in the layout's
    # start or end region, keeps its own width, pads what it holds and
    # scrolls it. Its padding follows where it sits: the edge on the
    # layout's boundary takes the outer inset, the others the inner inset,
    # and the top and bottom edges the outer inset where the layout has no
    # header or footer. divider: draws the rule on the edge that faces the
    # content; without one, the panel and the content share a single gap.
    # width: takes pixels or a CSS length; 0 zeroes the inline padding and
    # clips. The panel publishes the padding it applies as the container
    # padding, for what bleeds inside it. While it scrolls and its content
    # overflows, a controller makes it a keyboard stop when nothing inside
    # takes focus and, unless the host gave it a role, a group named
    # "Content" or by label:.
    #
    # Adapted from Astryx's LayoutPanel (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Layout/LayoutPanel.tsx at v0.7.22, its steps from
    # Layout/padding.stylex.ts, its scroll region from
    # hooks/useScrollRegionProps.ts. The original reads its side and the
    # filled regions from React contexts; here its stylesheet reads them
    # from the nearest layout's data attributes. Its width is
    # a rule in a <style> block carrying the page's Content
    # Security Policy nonce.
    #
    # @example A navigation panel at the start of a layout
    #   <%= astryx_component_layout do |layout| %>
    #     <% layout.with_start do %>
    #       <%= astryx_component_layout_panel(divider: true, width: 140, role: "navigation", label: "Sections") do %>...<% end %>
    #     <% end %>
    #     <div class="h-full overflow-auto p-4">...</div>
    #   <% end %>
    # @example A full-bleed inspector at the end
    #   <% layout.with_end do %>
    #     <%= astryx_component_layout_panel(padding: 0, width: "16rem", divider: true) do %>...<% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_layout_panel

      # The spacing scale's steps, for padding.
      STEPS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze
      # The scroll region's name while it overflows, unless label: names it.
      REGION_LABEL = "Content"
      # What a width may hold: a length, or a function of lengths (calc,
      # min, max, clamp). Nothing that could end the declaration or the
      # <style> block, quote, escape, or load anything.
      LENGTH = %r{\A[ \w%.,()+*/-]+\z}
      LOADS = /url\s*\(/i
      ZERO = /\A0+(?:\.0*)?[a-z%]*\z/i

      AGENT_RULES = [
        "Put the panel in an astryx_component_layout's with_start or with_end: its side, padding and rule follow the layout around it.",
        "It pads and scrolls what it holds: never add padding or overflow to its children. padding: 0 lets a list or a table reach its edges.",
        "Give it a width: (140, \"12rem\"); without one it is as wide as its content.",
        "role: \"navigation\" or \"complementary\" only for a top-level layout's panel, never in a nested layout; give it label: when the page has another landmark of that role.",
        "divider: true rules it off from the content; without it the panel and the content share one gap."
      ].freeze

      use_stimulus do
        on :root, if: :scrolls? do
          controller :"community--astryx-component-layout-panel" do
            register
            value :label, from: :region_label
            value :group, from: :group?
            action :morphed, on: :"turbo:morph-element"
          end
        end
      end

      option :divider, :boolean, default: false,
                                 doc: "Draws a 1px rule on the edge facing the content (a start panel's end, an end panel's start). Without it, and without padding:, the panel and the content share one gap."
      option :padding, :float,
             doc: "The inset on every edge, a step of the spacing scale (0 is edge to edge). Unset, each edge follows the layout around it."
      option :scrollable, :boolean, default: true,
                                    doc: "Scrolls what overflows (overflow: auto); false clips it, for a layout that grows with its content."
      option :label, :string,
             doc: "Names the landmark when role: is given, and the scroll region while it overflows (\"Content\" otherwise)."
      option :role, :string, doc: "A landmark role (navigation, complementary); kept as given, named only by label:."
      option :width, ActiveModel::Type::Value.new,
             doc: "The panel's width: a number of pixels or a CSS length (12rem). 0 zeroes the inline padding and clips."

      validates :padding, inclusion: { in: STEPS }, allow_nil: true

      part "astryx-component-layout-panel", "The panel: keeps its width, pads and scrolls what it holds",
           states: {
             "data-divider" => "set with divider: - the rule on the content-facing edge",
             "data-padding" => { condition: "padding: is given - the step", values: STEPS.map { _1.to_s.delete_suffix(".0") } },
             "data-scrollable" => "set when scrollable: (the default) - overflow: auto",
             "data-zero-width" => "set when width: is 0 - no inline padding, content clipped",
             "data-astryx-component-layout-panel-width" => "set with width: - the name its <style> block is scoped to"
           }

      # The width's <style> block, then the panel holding the block.
      # @api private
      def call
        safe_join([ width_style, element_tag(:div, content || "", **root_attributes) ].compact)
      end

      # The padding step, the rule, the scroll and the width the stylesheet
      # reads; the host's role, and its label when there is a role to name.
      # @api private
      def root_attributes
        super({
          "data-divider" => ("" if divider),
          "data-padding" => step(padding)&.to_s,
          "data-scrollable" => ("" if scrollable),
          "data-zero-width" => ("" if zero_width?),
          "data-astryx-component-layout-panel-width" => (width_scope if width_value),
          "role" => role.presence,
          "aria-label" => (label.presence if role.present?)
        }.compact)
      end

      # Whether the controller watches the overflow: only a panel that
      # scrolls can overflow, and a zero-width one clips.
      def scrolls? = scrollable && !zero_width?

      # The name the region takes while it is a group.
      def region_label = label.presence || REGION_LABEL

      # Whether the region becomes a group while it overflows: not when the
      # host gave it a role, which keeps only the host's name.
      def group? = role.blank?

      private

      def zero_width? = width_value.present? && width_value.match?(ZERO)

      # The width as CSS: a number is pixels, a string as given. A value
      # that is not a length is refused, logged, and the panel is not sized.
      def width_value
        return @width_value if defined?(@width_value)

        @width_value = case width
        when nil then nil
        when Integer then width.negative? ? refuse : "#{width}px"
        when Numeric then width.to_f.finite? && !width.to_f.negative? ? "#{width.to_f.to_s.delete_suffix(".0")}px" : refuse
        when String, Symbol then length?(width.to_s.strip) ? width.to_s.strip : refuse
        else refuse
        end
      end

      # The width's <style> block, scoped to the panel. The value passed
      # LENGTH, so nothing in it can close the element or the rule.
      def width_style
        return unless width_value

        sheet = "[data-astryx-component-layout-panel-width=\"#{width_scope}\"] { width: #{width_value}; }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- the value is held to LENGTH
      end

      # Named for the width, so two panels with one width share one name
      # and a render names it the same every time.
      def width_scope = @width_scope ||= Digest::SHA256.hexdigest(width_value)[0, 12]

      def length?(value)
        value.match?(LENGTH) && value.match?(/\S/) && !value.match?(LOADS) && balanced?(value)
      end

      def refuse
        Rails.logger.warn("astryx_component_layout_panel refused width: #{width.inspect[0, 80]} " \
                          "(a number of pixels or a CSS length: 140, \"12rem\", \"calc(100% - 2rem)\")")
        nil
      end

      # An open parenthesis would swallow the declarations after it.
      def balanced?(value)
        depth = 0
        value.each_char do |char|
          depth += { "(" => 1, ")" => -1 }.fetch(char, 0)
          return false if depth.negative?
        end
        depth.zero?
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

      # The scale's own step for a value (4 for 4.0), nil off the scale.
      def step(value) = STEPS.find { _1 == value }
    end
  end
end
