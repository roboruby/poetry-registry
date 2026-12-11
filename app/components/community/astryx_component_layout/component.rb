# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentLayout
    # A frame of five regions: a header, a row holding a start panel, the
    # content and an end panel, and a footer. The outer box reaches out
    # over the padding of the container it sits in (an Astryx card or
    # section) on all four sides, so the regions meet the container's
    # edges; the inner box, a column, sets that padding back to zero for
    # what it holds. With height: :fill (the default) the frame takes its
    # container's height and the content row the height the header and
    # footer leave; :auto grows with what it holds. The layout draws no
    # padding, rule or fill of its own: its regions do, from what it
    # publishes. The root says which regions are filled and the dividers'
    # default, each region's wrapper says which region it is, and the inner
    # box publishes the padding: step, the content width and the alignment
    # width as --astryx-layout-* custom properties. No JavaScript.
    #
    # Adapted from Astryx's Layout (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx,
    # packages/core/src/Layout/Layout.tsx at v0.7.22, its padding variables
    # from packages/core/src/Layout/padding.stylex.ts. The original's
    # contexts (the filled regions, the region a part sits in, the
    # dividers' default) are data attributes here, and its runtime content
    # width a custom property written in a <style> block carrying the
    # page's Content Security Policy nonce.
    #
    # @example A page with a side panel
    #   <%= astryx_component_layout(content_width: 960) do |layout| %>
    #     <% layout.with_header do %><h1 class="border-b p-4 text-lg font-semibold">Orders</h1><% end %>
    #     <% layout.with_start do %><nav aria-label="Sections" class="w-60 shrink-0 border-e p-4">...</nav><% end %>
    #     <div class="h-full overflow-auto p-4">...</div>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_layout

      HEIGHTS = %i[fill auto].freeze
      # The spacing scale's steps, for padding.
      STEPS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze
      # What a content width may hold: a length, or a keyword or function
      # of lengths (fit-content, calc, min, var). Nothing that could end the
      # declaration or the <style> block, quote, escape, or load anything.
      LENGTH = %r{\A[ \w%.,()+*/-]+\z}
      LOADS = /url\s*\(/i
      # A width the content row can subtract from itself: a plain length
      # or a calc, min, max or clamp of lengths. A percentage, an intrinsic
      # keyword or a bare var() keeps the row held to the width instead.
      PLAIN_LENGTH = /\A-?(?:\d+(?:\.\d+)?|\.\d+)[a-z]+\z/
      LENGTH_FUNCTION = /\A(?:calc|min|max|clamp)\(/

      AGENT_RULES = [
        "Use a layout for a page or a bounded box with named regions (a header, a side panel, scrolling content, a footer); stack plain items with flex instead.",
        "The block is the content; with_header, with_start, with_end and with_footer fill the other regions. A region left empty is absent.",
        "height: :fill (the default) needs a container with a height (h-*, an Astryx card held to one, a flex item that fills); the content then scrolls in its own region.",
        "Inside an Astryx card or section the layout reaches their edges by itself: never cancel their padding with margins.",
        "content_width: holds the content to a width (640 for forms, 960 for content pages); the regions' rules stay full width."
      ].freeze

      renders_one :header, doc: "The region above the row: a title bar, ruled off with border-b."
      renders_one :start, doc: "The panel before the content (left in a left-to-right page), with its own width and shrink-0."
      renders_one :end, doc: "The panel after the content (right in a left-to-right page), with its own width and shrink-0."
      renders_one :footer, doc: "The region below the row: actions or a status line, ruled off with border-t."

      option :height, :symbol, default: :fill,
                               doc: "fill takes the container's height and gives the content row the rest; auto grows with the content."
      option :content_width, ActiveModel::Type::Value.new,
             doc: "The width the content is held to and centred in: a number of pixels or a CSS length (60ch, 40rem)."
      option :padding, :float,
             doc: "The inset of this layout's own regions at its outer edges, a step of the spacing scale. Unset, its regions take the container's."
      option :default_has_dividers, ActiveModel::Type::Value.new,
             doc: "Whether the header and footer parts inside draw their rule when they do not say. Unset, they follow a layout around this one."

      validates :height, inclusion: { in: HEIGHTS }
      validates :padding, inclusion: { in: STEPS }, allow_nil: true
      validates :default_has_dividers, inclusion: { in: [ true, false ] }, allow_nil: true

      part "astryx-component-layout", "The outer box: the host's classes land here, and it reaches out over its container's padding",
           states: {
             "data-height" => { condition: "always - the height behaviour", values: HEIGHTS.map(&:to_s) },
             "data-has-header" => "set when the header region is filled; data-has-start, data-has-end and data-has-footer likewise",
             "data-default-has-dividers" => { condition: "default_has_dividers: is given", values: %w[true false] }
           }
      part "astryx-component-layout-inner", "The column of header, row and footer; it sets the container padding to zero for what it holds and publishes the --astryx-layout-* properties",
           states: { "data-astryx-component-layout-width" => "set with content_width: - the name its <style> block is scoped to" }
      part "astryx-component-layout-middle", "The row of the start panel, the content region and the end panel; it takes the height the header and footer leave",
           states: { "data-content-width" => { condition: "content_width: is given - how the row holds to it", values: %w[constrained start end column] } }
      part "astryx-component-layout-area", "A region's wrapper: the content's is a box that fills the row, the others lay out as their content (display: contents)",
           states: { "data-area" => { condition: "always - the region", values: %w[header start content end footer] } }

      # The dividers' default of each layout being rendered that sets one,
      # innermost last.
      DIVIDERS_DEFAULTS = :astryx_component_layout_dividers_defaults

      # The default_has_dividers: of the nearest layout being rendered
      # around the caller that sets one, nil outside any. A header or footer
      # part that does not say whether it draws its rule reads it while it
      # renders inside the layout's block, so its data-divider and its rule
      # are decided together on the server.
      def self.dividers_default = Thread.current[DIVIDERS_DEFAULTS]&.last

      # The outer box holding the content width's <style> block and the
      # column: the header, the row and the footer. The block and the
      # regions are rendered here, inside the dividers' default.
      # @api private
      def call
        with_dividers_default do
          column = safe_join([ area(:header), middle, area(:footer) ].compact)
          element_tag(:div, safe_join([ width_style, element_tag(:div, column, **inner_attributes) ].compact), **root_attributes)
        end
      end

      # The root's attributes: the height behaviour, the regions filled and
      # the dividers' default, for the parts inside to read.
      # @api private
      def root_attributes
        super({
          "data-height" => height.to_s,
          "data-has-header" => filled[:header] && "",
          "data-has-start" => filled[:start] && "",
          "data-has-end" => filled[:end] && "",
          "data-has-footer" => filled[:footer] && "",
          "data-default-has-dividers" => default_has_dividers&.to_s
        }.compact)
      end

      private

      # Publishes default_has_dividers: to the parts rendered inside, for
      # as long as the render lasts; a layout that does not set it leaves
      # the one around it in place.
      def with_dividers_default
        return yield if default_has_dividers.nil?

        defaults = Thread.current[DIVIDERS_DEFAULTS] ||= []
        defaults.push(default_has_dividers)
        begin
          yield
        ensure
          defaults.pop
        end
      end

      # The column's attributes: the padding step's classes and the name
      # the content width's <style> block is scoped to.
      def inner_attributes
        classes = classnames(css(:inner), Style::PADDING_X[step(padding)], Style::PADDING_Y[step(padding)])
        element_attributes(:inner, { "class" => classes, "data-astryx-component-layout-width" => (width_scope if width_value) }.compact)
      end

      # The row: the start panel, the content region, the end panel.
      def middle
        row = safe_join([ area(:start), content_area, area(:end) ].compact)
        element_tag(:div, row, **element_attributes(:middle, { "data-content-width" => width_mode }.compact))
      end

      def content_area
        element_tag(:div, content || "", **element_attributes(:area, { "class" => css(:content), "data-area" => "content" }))
      end

      # A filled region in its wrapper; nil when the slot is empty.
      def area(name)
        html = filled[name] or return

        element_tag(:div, html, **element_attributes(:area, { "data-area" => name.to_s }))
      end

      # Each region's rendered HTML, nil when its slot is unset or renders
      # nothing: an empty region is absent, so its neighbours meet the edge.
      def filled
        @filled ||= %i[header start end footer].index_with { |name| public_send(name)&.to_s.presence }
      end

      # How the row holds to the content width. With no panel, the content
      # region is held to it (column); with one, the row is, and a content
      # part inside reaches the open side (start, end); with both panels, or
      # a width the row cannot subtract from, the row is held to it whole.
      def width_mode
        return unless width_value
        return "constrained" if !alignable? || (filled[:start] && filled[:end])
        return "start" if filled[:start]
        return "end" if filled[:end]

        "column"
      end

      # The content width as CSS: a number is pixels, a string as given.
      # A value that is not a length is refused, logged, and the content
      # is not held.
      def width_value
        return @width_value if defined?(@width_value)

        @width_value = case content_width
        when nil then nil
        when Integer then "#{content_width}px"
        when Numeric then content_width.to_f.finite? ? "#{content_width.to_f.to_s.delete_suffix(".0")}px" : refuse
        when String, Symbol then length?(content_width.to_s.strip) ? content_width.to_s.strip : refuse
        else refuse
        end
      end

      def alignable?
        return true if content_width.is_a?(Numeric)

        value = width_value.downcase
        !value.include?("%") && (value == "0" || value.match?(PLAIN_LENGTH) || value.match?(LENGTH_FUNCTION))
      end

      # The content width's <style> block, scoped to the column. The value
      # passed LENGTH, so nothing in it can close the element or the rule.
      def width_style
        return unless width_value

        declarations = [ "--astryx-layout-content-width: #{width_value};" ]
        declarations << "--astryx-layout-alignment-width: #{width_value};" if alignable?
        sheet = "[data-astryx-component-layout-width=\"#{width_scope}\"] { #{declarations.join(" ")} }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- the value is held to LENGTH
      end

      # Named for the width, so two layouts with one width share one name
      # and a render names it the same every time.
      def width_scope = @width_scope ||= Digest::SHA256.hexdigest(width_value)[0, 12]

      def length?(value)
        value.match?(LENGTH) && value.match?(/\S/) && !value.match?(LOADS) && balanced?(value)
      end

      def refuse
        Rails.logger.warn("astryx_component_layout refused content_width: #{content_width.inspect[0, 80]} " \
                          "(a number of pixels or a CSS length: 640, \"60ch\", \"calc(100% - 2rem)\")")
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
