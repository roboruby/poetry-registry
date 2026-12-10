# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentGrid
    # A CSS grid container. columns: takes a count, exactly that many equal
    # tracks at every width (a count never reflows), or a minimum width,
    # { min_width: 240, max: 4, repeat: :fill }, which fits as many tracks
    # of at least that width as the row holds, at most max of them, and
    # lets a lone track shrink to a container narrower than the minimum.
    # Unset, the grid is one column. The gaps take a step of the spacing
    # scale (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10), row_height: sizes the
    # implicit rows in pixels, align: and justify: place the items in their
    # cells. The block yields the grid: grid.span(columns: 2, rows: 2) { }
    # is an item that spans tracks, written in place among the other
    # items, so the items keep the order they are written in. No
    # JavaScript.
    #
    # Adapted from Astryx's Grid and GridSpan (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Grid/Grid.tsx and GridSpan.tsx at v0.7.22. The
    # original's track template and row height are runtime values: here
    # they are custom properties written in a <style> block carrying the
    # page's Content Security Policy nonce, built from numbers alone, and
    # the root reads them through its classes, so a host's class still
    # wins. Its width, height, maxWidth and minHeight are the host's
    # classes (w-full, max-w-md, min-h-64).
    #
    # @example Cards that reflow: at most three columns, each at least 240px
    #   <%= astryx_component_grid(columns: { min_width: 240, max: 3 }, gap: 4, class: "w-full") do |grid| %>
    #     <%= grid.span(columns: :full) do %><h2 class="text-lg font-semibold">Projects</h2><% end %>
    #     <% projects.each do |project| %>
    #       <%= poetry_card { project.name } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_grid

      # The spacing scale's steps, for every gap.
      STEPS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze
      ALIGNMENTS = Style::ALIGN.keys.freeze
      # The keys a responsive columns: hash takes, and its repeat values:
      # fill keeps empty tracks, fit collapses them so the items stretch.
      COLUMN_KEYS = %i[min_width max repeat].freeze
      REPEATS = { fill: "auto-fill", fit: "auto-fit" }.freeze

      AGENT_RULES = [
        "For columns that must survive a phone, pass columns: { min_width: 240, max: 4 }: at most four columns of at least 240px, one full-width column when narrow. A count (columns: 4) never reflows; keep it for rows that must stay fixed, such as a week.",
        "Space items with gap:, row_gap: and column_gap:, never margins: each takes a step of the scale (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10).",
        "An item that spans tracks is grid.span(columns: 2, rows: 2) { ... } inside the grid's block, written where it falls among the other items; columns: :full spans every column.",
        "Size the grid with classes (w-full, max-w-md, min-h-64): it takes no width or height option."
      ].freeze

      option :columns, ActiveModel::Type::Value.new,
             doc: "A count of equal tracks (3), which never reflows, or { min_width: 240, max: 4, repeat: :fill }: tracks of at least min_width pixels, at most max of them, repeat :fill keeping empty tracks or :fit collapsing them. Unset, one column."
      option :row_height, ActiveModel::Type::Value.new,
             doc: "The height of each implicit row, in pixels; pair it with grid.span(rows: N) for tiles of different heights."
      option :gap, :float, doc: "The space between rows and columns: a step of the spacing scale."
      option :row_gap, :float, doc: "The space between rows, over gap."
      option :column_gap, :float, doc: "The space between columns, over gap; a capped columns: subtracts it."
      option :align, :symbol, doc: "How items sit in their cells vertically (align-items). Unset, an item with no size of its own stretches."
      option :justify, :symbol, doc: "How items sit in their cells horizontally (justify-items). Unset, an item with no size of its own stretches."

      validates :gap, :row_gap, :column_gap, inclusion: { in: STEPS }, allow_nil: true
      validates :align, :justify, inclusion: { in: ALIGNMENTS }, allow_nil: true

      part "astryx-component-grid", "The grid container: its children, and the spans among them, are its items",
           states: {
             "data-columns" => "set when columns: is a count: the count",
             "data-gap" => "set when gap: is: the step, as written on the scale (0.5, 2)",
             "data-align" => { condition: "set when align: is", values: ALIGNMENTS.map(&:to_s) },
             "data-justify" => { condition: "set when justify: is", values: ALIGNMENTS.map(&:to_s) },
             "data-astryx-component-grid-tracks" => "set when columns: or row_height: is: the name its <style> block is scoped to"
           },
           vars: {
             "--astryx-component-grid-columns" => "The track template the grid's <style> block computes from columns:",
             "--astryx-component-grid-row-height" => "The implicit row height from row_height:"
           }
      part "astryx-component-grid-span", "An item spanning columns or rows: a one-column grid of its own, so what it holds fills it"

      # The grid, after the <style> block holding its computed tracks.
      # @api private
      def call
        grid = element_tag(:div, content || "", **root_attributes)
        sheet = tracks_style
        sheet ? safe_join([ sheet, grid ]) : grid
      end

      # An item that spans tracks, rendered where it is written among the
      # grid's items. columns: takes a count of 1 to 12 or :full (every
      # column, first to last); rows: a count of 1 to 12. Unset, the span
      # leaves the item's placement to the grid (and to the classes given).
      # The span's own counts win over a placement in the classes given.
      #
      # @example A tile two columns wide and two rows tall
      #   <%= grid.span(columns: 2, rows: 2) do %>
      #     <%= poetry_card { "Weekly traffic" } %>
      #   <% end %>
      # @param columns [Integer, Symbol, nil] the columns it spans, or :full
      # @param rows [Integer, nil] the rows it spans
      # @param attributes [Hash] the element's own attributes (class, id, aria)
      # @return [ActiveSupport::SafeBuffer] the span
      def span(columns: nil, rows: nil, **attributes, &block)
        columns = columns.to_sym if columns.is_a?(String)
        across = span_class(Style::SPAN_COLUMNS, columns, :columns)
        down = span_class(Style::SPAN_ROWS, rows, :rows)
        own = attributes.except(:class, "class")
        own["class"] = classnames(css(:span), attributes[:class] || attributes["class"], across, down)
        element_tag(:div, block ? helpers.capture(&block) : "", **element_attributes(:span, own))
      end

      # The root's attributes: the count, gap and alignment as the original
      # reflects them, and the name its <style> block is scoped to.
      # @api private
      def root_attributes
        attrs = {}
        attrs["data-columns"] = columns.to_s if track_count
        attrs["data-gap"] = step(gap).to_s unless gap.nil?
        attrs["data-align"] = align.to_s unless align.nil?
        attrs["data-justify"] = justify.to_s unless justify.nil?
        attrs["data-astryx-component-grid-tracks"] = tracks_scope if tracks_declarations.any?
        super(attrs)
      end

      # The root's classes: the dictionary's, then the tracks, gaps and
      # alignment picked by value. The caller's classes come after these
      # and win.
      # @api private
      def css(element = nil, **options)
        element ? super : classnames(super, *layout_classes)
      end

      private

      def layout_classes
        [
          template ? Style::TRACKS : Style::ONE_TRACK,
          (Style::ROW_HEIGHT if row_height_value),
          Style::GAP[step(gap)],
          Style::ROW_GAP[step(row_gap)],
          Style::COLUMN_GAP[step(column_gap)],
          Style::ALIGN[align],
          Style::JUSTIFY[justify]
        ].compact
      end

      # The track template, as the original computes it; nil for the one
      # column a grid has unset (or given a count below one).
      def template
        return @template if defined?(@template)

        @template = computed_template
      end

      def computed_template
        return "repeat(#{track_count}, 1fr)" if track_count&.positive?
        return if track_count || responsive.nil?

        responsive_template(*responsive)
      end

      # A count of tracks: columns: given as an integer.
      def track_count = columns.is_a?(Integer) ? columns : nil

      # [min width, cap, repeat keyword] from a columns: hash; nil for a
      # count or nothing, and refused for anything else.
      def responsive
        return @responsive if defined?(@responsive)

        @responsive = read_responsive
      end

      def read_responsive
        return if columns.nil? || columns.is_a?(Integer)
        return read_columns(columns.to_h.symbolize_keys) if columns.is_a?(Hash)

        refuse("columns: #{columns.inspect[0, 80]} is not a count or a { min_width: } hash")
      end

      def read_columns(spec)
        unknown = spec.keys - COLUMN_KEYS
        return refuse("columns: takes #{COLUMN_KEYS.join(", ")}, not #{unknown.join(", ")}") if unknown.any?

        min_width = pixels(spec[:min_width])
        return refuse("columns: min_width: #{spec[:min_width].inspect[0, 40]} is not a number of pixels") unless min_width

        cap = spec[:max]
        return refuse("columns: max: #{cap.inspect[0, 40]} is not a count") unless cap.nil? || cap.is_a?(Integer)

        repeat = REPEATS[(spec[:repeat] || :fill).to_s.to_sym]
        return refuse("columns: repeat: #{spec[:repeat].inspect[0, 40]} is not :fill or :fit") unless repeat

        [ min_width, cap&.positive? ? cap : nil, repeat ]
      end

      # Tracks of at least min_width, as many as fit. With a cap, a track's
      # least width is also the width it would have with cap columns in the
      # row, gaps subtracted, so no more than cap fit, and its most stays
      # 1fr, so the columns present fill the row (a lone one on a phone
      # takes it whole). min(100%, ...) lets one track shrink to a container
      # narrower than its least width instead of overflowing it.
      def responsive_template(min_width, cap, repeat)
        least = cap ? "max(#{min_width}, #{per_column(cap)})" : min_width
        "repeat(#{repeat}, minmax(min(100%, #{least}), 1fr))"
      end

      # The width of one of cap columns filling the row, less the column
      # gaps between them.
      def per_column(cap)
        between = step(column_gap) || step(gap)
        return "calc(100% / #{cap})" unless between

        "calc((100% - #{cap - 1} * calc(var(--spacing) * #{between})) / #{cap})"
      end

      def row_height_value
        return @row_height_value if defined?(@row_height_value)

        return @row_height_value = nil if row_height.nil?

        @row_height_value = pixels(row_height) || refuse("row_height: #{row_height.inspect[0, 40]} is not a number of pixels")
      end

      def tracks_declarations
        @tracks_declarations ||= [
          ("--astryx-component-grid-columns: #{template};" if template),
          ("--astryx-component-grid-row-height: #{row_height_value};" if row_height_value)
        ].compact
      end

      # The tracks' <style> block, scoped to the grid. Every value in it is
      # built here from numbers and fixed words, so nothing a caller passes
      # can close the rule or the element.
      def tracks_style
        return if tracks_declarations.empty?

        sheet = "[data-astryx-component-grid-tracks=\"#{tracks_scope}\"] { #{tracks_declarations.join(" ")} }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- built from numbers alone
      end

      # Named for the declarations, so two grids with the same tracks share
      # one name and a render names it the same every time.
      def tracks_scope = @tracks_scope ||= Digest::SHA256.hexdigest(tracks_declarations.join)[0, 12]

      # A finite number of zero or more as CSS pixels, nil otherwise.
      def pixels(value)
        return unless value.is_a?(Numeric) && value.real? && value.to_f.finite? && !value.negative?

        "#{value.is_a?(Integer) ? value : value.to_f.to_s.delete_suffix(".0")}px"
      end

      # A span's class for a count on its map; a value off the map is
      # refused.
      def span_class(map, value, name)
        return if value.nil?

        map.fetch(value) { refuse("span #{name}: #{value.inspect[0, 40]} is not one of #{map.keys.map(&:inspect).join(", ")}") }
      end

      # Raises in development and test; logs elsewhere and leaves the value
      # unset.
      def refuse(message)
        message = "astryx_component_grid #{message}"
        raise ArgumentError, message if strict_passthrough?

        log_misuse(message)
        nil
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

      # The scale's own step for a value (2 for 2.0), nil off the scale.
      def step(value) = STEPS.find { _1 == value }
    end
  end
end
