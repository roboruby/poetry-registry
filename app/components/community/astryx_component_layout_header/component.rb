# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentLayoutHeader
    # The top bar of a layout: a page title, an app bar, a toolbar. An outer
    # shell keeps its height and draws the 1px rule along its bottom edge;
    # an inner box holds the content, padded with the layout's inset (its
    # outer padding on the top and the sides, its inner padding on the edge
    # facing the content, 16px each when nothing publishes one), held to
    # the layout's content width and centred. The inner box publishes the
    # padding it applies as --astryx-container-padding-*, for what bleeds to
    # its edges. Whether the rule is drawn is decided on the server:
    # divider: says, and unset it follows the nearest layout being rendered
    # around it that sets default_has_dividers:, else none. data-divider
    # marks a drawn rule, which the layout reads to keep the content's
    # padding on that side. No JavaScript.
    #
    # Adapted from Astryx's LayoutHeader (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Layout/LayoutHeader.tsx at v0.7.22, its padding from
    # Layout/padding.stylex.ts. The original's dividers context is the
    # layout's default read on the server, and its runtime height a rule in
    # a <style> block carrying the page's Content Security Policy nonce.
    #
    # @example A title bar with actions
    #   <%= astryx_component_layout do |layout| %>
    #     <% layout.with_header do %>
    #       <%= astryx_component_layout_header(divider: true) do %>
    #         <div class="flex items-center justify-between gap-2">
    #           <h4 class="text-sm font-semibold">Dashboard</h4>
    #           <%= poetry_button { "New Item" } %>
    #         </div>
    #       <% end %>
    #     <% end %>
    #     ...
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_layout_header

      # The spacing scale's steps, for padding and padding_block_end.
      STEPS = Community::AstryxComponentLayout::Component::STEPS
      # What a height may hold: a length, or a keyword or function of
      # lengths. Nothing that could end the declaration or the <style>
      # block, quote, escape, or load anything.
      LENGTH = %r{\A[ \w%.,()+*/-]+\z}
      LOADS = /url\s*\(/i

      AGENT_RULES = [
        "Put it in a layout's header region (layout.with_header); it pads itself with the layout's inset, so give its content no padding of its own.",
        "divider: true draws the rule under it; leave it unset to follow the layout's default_has_dividers:.",
        "padding: 0 for content that pads itself (a top nav); padding_block_end: 0 docks a tab strip on the rule.",
        "role: \"banner\" only for the site-wide header, never in a nested layout; label: names the landmark."
      ].freeze

      option :divider, ActiveModel::Type::Value.new,
             doc: "Whether the rule along the bottom edge is drawn. Unset, it follows the nearest layout around that sets default_has_dividers:, else none."
      option :height, ActiveModel::Type::Value.new,
             doc: "The header's height: a number of pixels or a CSS length (3rem)."
      option :padding, :float,
             doc: "The padding on every edge, a step of the spacing scale; it replaces the layout's inset, 0 is full bleed."
      option :padding_block_end, :float,
             doc: "The padding on the bottom edge alone, a step of the spacing scale, over padding: (0 docks a tab strip on the rule)."
      option :label, :string, doc: "The landmark's accessible name (aria-label), with role:."

      validates :divider, inclusion: { in: [ true, false ] }, allow_nil: true
      validates :padding, inclusion: { in: STEPS }, allow_nil: true
      validates :padding_block_end, inclusion: { in: STEPS }, allow_nil: true

      part "astryx-component-layout-header", "The outer shell: the host's classes, role: and label: land here; it keeps the height and draws the rule",
           states: {
             "data-divider" => { condition: "the rule is drawn - divider: true, or unset under a layout whose default is true", values: %w[true] },
             "data-astryx-component-layout-header-height" => "set with height: - the name its <style> block is scoped to"
           }
      part "astryx-component-layout-header-inner", "The inner box: it holds the content, applies the padding, holds to the layout's content width, and publishes --astryx-container-padding-*"

      # The shell holding the height's <style> block and the inner box.
      # @api private
      def call
        inner = element_tag(:div, content || "", **element_attributes(:inner, { "class" => inner_classes }))
        element_tag(:div, safe_join([ height_style, inner ].compact), **root_attributes)
      end

      # The shell's attributes: the landmark's name, whether the rule is
      # drawn, and the name the height's <style> block is scoped to.
      # @api private
      def root_attributes
        super({
          "aria-label" => label.presence,
          "data-divider" => divided? ? "true" : nil,
          "data-astryx-component-layout-header-height" => (height_scope if height_value)
        }.compact)
      end

      private

      # Whether the rule is drawn: divider: when given, else the nearest
      # layout's default being rendered around this header, else none.
      def divided?
        return divider unless divider.nil?

        Community::AstryxComponentLayout::Component.dividers_default || false
      end

      def inner_classes
        classnames(css(:inner), Style::PADDING[step(padding)], Style::PADDING_BLOCK_END[step(padding_block_end)])
      end

      # The height as CSS: a number is pixels, a string as given. A value
      # that is not a length is refused, logged, and sets no height.
      def height_value
        return @height_value if defined?(@height_value)

        @height_value = case height
        when nil then nil
        when Integer then "#{height}px"
        when Numeric then height.to_f.finite? ? "#{height.to_f.to_s.delete_suffix(".0")}px" : refuse
        when String, Symbol then length?(height.to_s.strip) ? height.to_s.strip : refuse
        else refuse
        end
      end

      # The height's <style> block, scoped to the shell. The value passed
      # LENGTH, so nothing in it can close the element or the rule.
      def height_style
        return unless height_value

        sheet = "[data-astryx-component-layout-header-height=\"#{height_scope}\"] { height: #{height_value}; }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- the value is held to LENGTH
      end

      # Named for the height, so two headers with one height share one name
      # and a render names it the same every time.
      def height_scope = @height_scope ||= Digest::SHA256.hexdigest(height_value)[0, 12]

      def length?(value)
        value.match?(LENGTH) && value.match?(/\S/) && !value.match?(LOADS) && balanced?(value)
      end

      def refuse
        Rails.logger.warn("astryx_component_layout_header refused height: #{height.inspect[0, 80]} " \
                          "(a number of pixels or a CSS length: 56, \"3.5rem\", \"calc(100% - 2rem)\")")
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
      # no request or session to keep one in (a broadcast rendered in a
      # job).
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
