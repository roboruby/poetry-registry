# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentTable
    # A data table: rows: and the columns its block declares become Poetry's
    # table parts (a real <table> with <thead>, <tbody>, <tr>, <th scope=col>
    # and <td>) inside a scroll region that scrolls sideways when the
    # columns' floors do not fit. The look is the original's: 14/20 cells,
    # headings 14/20 semibold in the muted colour, 1px rules, three
    # densities, rows, columns, a grid or no dividers, striped rows and a
    # hover wash.
    #
    # Data mode: table.column(key:, header:, width:, align:) { |row| ... }
    # adds a column; without a block the cell shows the row's value at key
    # (a hash key or a method), as text. width: is table.proportional(n,
    # min_width:) or table.pixel(n): proportional columns share the width by
    # their shares (120px floor; 60px for a column given no width), pixel
    # columns keep theirs, and the table never shrinks below the sum of the
    # floors, so it scrolls. With no columns declared, they are read from
    # the first rows' keys. An empty rows: shows a compact "No data" empty
    # state (with_empty_state replaces it; empty_row: false leaves the body
    # empty).
    #
    # Children mode: with no rows:, the block composes the sections with
    # table.header, table.body and table.footer, each holding table.row with
    # table.header_cell and table.cell. Columns then follow their content.
    #
    # Hooks other items build on: table.custom_row(predicate) { |row| cells }
    # renders a row's own cells in place of the columns' (one full-width
    # table.cell(colspan: table.column_count), say); table.row_attributes
    # { |row, index| { data: { selected: true } } } adds attributes to each
    # body row (data-selected paints the selection wash); a column's other
    # options are kept on it for a plugin to read.
    #
    # The original's three row plugins come with it, each wired only when
    # it is asked for. Sort: table.column(..., sortable: true) puts the
    # sortable header control in the heading (the label and a Sort button
    # whose glyph shows the direction); sort: { key:, direction: } is the
    # sort at load, applied here so the first paint is sorted; sort_value:
    # is what a column's rows compare by. Selection: selection: true adds a
    # leading column of boxes and a select-all box in its heading.
    # Expansion: table.expanded_row(predicate) { |row| panel } adds a
    # leading column of chevrons, each opening a panel row under its row.
    # The controller does the rest in the browser and dispatches
    # sort-change, selection-change and expansion-change.
    #
    # The original's other header and row plugins come with it too. A
    # column's header_before:, header_after:, header_overlay: and
    # header_below: seat a host's controls in its heading (a filter funnel
    # after the Sort button). row_status: adds a status gutter before the
    # boxes; group_by: draws a header row per group that folds it;
    # sticky_columns: pins columns to the region's edges; row_filter: wires
    # --filter, which hides the rows it does not list; hidden_columns:
    # wires --hide-columns, the widths and spans following the columns
    # shown. Select-all reads the rows shown, the stripes and the last rule
    # skip hidden rows, and group-change, filter-change and columns-change
    # say what changed.
    #
    # Adapted from Astryx's Table (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Table/Table.tsx,
    # BaseTable.tsx, TableHeader.tsx, TableBody.tsx, TableFooter.tsx,
    # TableRow.tsx, TableCell.tsx, TableHeaderCell.tsx, columnUtils.ts,
    # table.stylex.ts, rowPaint.ts and useTableCellStyles.ts at v0.7.22, with
    # its plugins plugins/sortable/useTableSortable.tsx,
    # useTableSortableState.tsx, plugins/selection/useTableSelection.tsx,
    # useTableSelectionState.tsx, plugins/rowExpansion/useTableRowExpansion.tsx,
    # plugins/rowStatus/useTableRowStatus.tsx, plugins/groupedRows/useTableGroupedRows.tsx,
    # plugins/stickyColumns/useTableStickyColumns.tsx, plugins/filtering/useTableFiltering.tsx
    # and tableHeaderControl.stylex.ts. The column widths are runtime values
    # there: here they are a <style> block carrying the page's Content
    # Security Policy nonce, built from numbers alone.
    #
    # @example Users with a hover wash
    #   <%= astryx_component_table(rows: @users, id_key: :id, hover: true, label: "Users") do |table| %>
    #     <% table.column(key: :name, header: "Name", width: table.proportional(1)) %>
    #     <% table.column(key: :email, header: "Email", width: table.proportional(2)) { |user| mail_to(user.email) } %>
    #     <% table.column(key: :age, header: "Age", width: table.pixel(80), align: :end) %>
    #   <% end %>
    # @example Sortable columns, sorted by name at load, a role sorted by its rank
    #   <%= astryx_component_table(rows: @users, id_key: :id, sort: { key: :name, direction: :ascending }) do |table| %>
    #     <% table.column(key: :name, header: "Name", sortable: true) %>
    #     <% table.column(key: :role, header: "Role", sortable: true, sort_value: ->(user) { ROLE_RANK.index(user.role) }) %>
    #     <% table.column(key: :age, header: "Age", width: table.pixel(80), sortable: true) %>
    #   <% end %>
    # @example Selection, cleared from a button outside the table
    #   <%= astryx_component_table(rows: @users, id_key: :id, selection: true, selected: [ "2" ], row_label: :name, id: "users") do |table| %>
    #     <% table.column(key: :name, header: "Name") %>
    #   <% end %>
    #   <%= poetry_button(variant: :ghost, command: "--clear-selection", commandfor: "users") { "Unselect All" } %>
    # @example Rows that open a detail panel
    #   <%= astryx_component_table(rows: @orders, id_key: :id, expanded: [ "ord-1001" ], row_label: :customer) do |table| %>
    #     <% table.column(key: :customer, header: "Customer") %>
    #     <% table.expanded_row(->(order) { order.items.any? }) do |order| %>
    #       <%= render "orders/items", order: %>
    #     <% end %>
    #   <% end %>
    # @example Grouped rows, a pinned name, a status gutter and a filter the page drives
    #   <%= astryx_component_table(rows: @people, id_key: :id, id: "people", group_by: :team, row_filter: true,
    #                              sticky_columns: { start: [ :name ] }, row_status: ->(person) { { color: :accent, label: "New" } if person.new? }) do |table| %>
    #     <% table.column(key: :name, header: "Name", width: table.pixel(180)) %>
    #     <% table.column(key: :role, header: "Role", header_after: render("people/role_filter")) %>
    #   <% end %>
    #   <%= poetry_button(variant: :ghost, command: "--filter", commandfor: "people", value: [ "1", "4" ].to_json) { "Engineers" } %>
    # @example Columns a page hides and shows
    #   <%= astryx_component_table(rows: @models, id_key: :id, id: "models", hidden_columns: [ "price" ]) do |table| %>
    #     <% table.column(key: :name, header: "Model") %>
    #     <% table.column(key: :price, header: "Price", width: table.pixel(120)) %>
    #   <% end %>
    #   <%= poetry_button(variant: :ghost, command: "--hide-columns", commandfor: "models", value: "") { "Show every column" } %>
    # @example Composed sections with a footer
    #   <%= astryx_component_table(label: "Invoice") do |table| %>
    #     <%= table.header { table.row { table.header_cell { "Item" } + table.header_cell(align: :end) { "Amount" } } } %>
    #     <%= table.body { table.row { table.cell { "Design" } + table.cell(align: :end) { "$1,200" } } } %>
    #     <%= table.footer { table.row { table.cell { "Total" } + table.cell(align: :end) { "$1,200" } } } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_table

      DENSITIES = %i[compact balanced spacious].freeze
      DIVIDERS = %i[rows columns grid none].freeze
      VERTICAL_ALIGNS = %i[middle top bottom].freeze
      TEXT_OVERFLOWS = %i[wrap truncate].freeze
      ALIGNS = %i[start center end].freeze
      # The original's floors: a proportional column's, a column given no
      # width, and the pixels a character takes when columns are read from
      # the rows.
      DEFAULT_MIN_COLUMN_WIDTH = 120
      DEFAULT_FLEXIBLE_COLUMN_MIN_WIDTH = 60
      PX_PER_CHAR = 8

      SORT_DIRECTIONS = %w[ascending descending].freeze
      # The leading columns the plugins add, their keys and widths: the
      # original's selection column is 36px, its chevron column 40px.
      SELECTION_KEY = "__selection"
      EXPANSION_KEY = "__expansion"
      SELECTION_WIDTH = 36
      EXPANSION_WIDTH = 40
      # The row status gutter the original's rowStatus plugin puts first: 28px.
      ROW_STATUS_KEY = "__rowStatus"
      ROW_STATUS_WIDTH = 28
      # Row status colours: the original's named colours, each a theme token
      # in the stylesheet, and the icon a semantic status shows.
      STATUS_COLORS = %w[accent success error warning red orange green yellow blue gray].freeze
      STATUS_ICONS = { "success" => :"circle-check", "warning" => :"triangle-alert", "error" => :"circle-x" }.freeze
      # A heading's seats for a plugin's controls: before the label, after
      # the sort row, laid over the cell and below the label row.
      SEATS = %i[before after overlay below].freeze
      # The grouping a single group_by: stands for.
      DEFAULT_GROUPING = "default"
      # A sort value both sides read as a number.
      SORT_NUMBER = /\A-?(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?\z/i

      # A column: its key, heading, width, alignment, the options a plugin
      # reads, the block that renders its cells, its sort key and sort
      # value (nil when it does not sort), the host's attributes for its
      # <th>, and its kind (:data, or a plugin's :selection or :expansion).
      Column = Data.define(:key, :header, :width, :align, :options, :renderer, :sort_key, :sort_value,
                           :header_attributes, :kind, :seats)
      # A width: :proportional (a share, with a floor in pixels) or :pixel.
      Width = Data.define(:type, :value, :min_width)

      AGENT_RULES = [
        "Pass rows: and declare each column with table.column(key:, header:, width:, align:) inside the block; a block on the column renders rich cells.",
        "width: is table.proportional(n, min_width:) or table.pixel(n), never a bare number; leave it out for an equal share with a 60px floor.",
        "Without rows:, compose the sections with table.header, table.body and table.footer holding table.row, table.header_cell and table.cell.",
        "Give the table label: when the page has more than one; its scroll region is named after it.",
        "Sort with sortable: true on a column and sort: { key:, direction: } for the load's order; sort_value: ->(row) { } is what it compares.",
        "Selection and expansion need id_key: so the events and commands name rows; give row_label: so each box and chevron is named."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-table" do
            register
            action :morphed, on: :"turbo:morph-element"
            action :press, on: :click, if: :pressable?
            action :checked, on: :"poetry:checkbox:change", if: :selection_on?
            action :command, on: :command, if: :plugged?
            value :sort, from: :sort_json, if: :sortable?
            value :allow_unsorted, from: :allow_unsorted_text, if: :sortable?
            value :multi_sort, from: :multi_sort_text, if: :sortable?
            value :words, from: :words_json, if: :sortable?
          end
        end
      end

      option :rows, ActiveModel::Type::Value.new,
             doc: "The rows: hashes or objects. Unset, the block composes the table's sections itself (children mode)."
      option :label, :string, doc: "Names the table (aria-label) and its scroll region; the region is \"Table\" otherwise."
      option :labelled_by, :string, doc: "The id of the element that names the table and its scroll region."
      option :density, :symbol, default: :balanced, doc: "Cell padding: compact (4/8px), balanced (8/12px) or spacious (12/16px)."
      option :dividers, :symbol, default: :rows, doc: "Rules between cells: rows, columns, grid or none. The heading row is always ruled."
      option :striped, :boolean, default: false, doc: "Paints every even body and footer row in the muted colour."
      option :hover, :boolean, default: false, doc: "Washes the body row under the pointer, on devices that hover."
      option :vertical_align, :symbol, default: :middle, doc: "Where body cells sit in their row: middle, top or bottom."
      option :text_overflow, :symbol, default: :wrap,
                                       doc: "wrap (text wraps, the row grows) or truncate (one line with an ellipsis; " \
                                            "default-rendered text shows the full text in a tooltip when cut)."
      option :id_key, ActiveModel::Type::Value.new,
             doc: "Each row's identity, written as data-key on its <tr>: a key (:id) or a proc (->(row) { row.slug })."
      option :row_index_start, :integer,
             doc: "The aria-rowindex of the first body row (a page's offset plus one); turns on aria-rowindex and aria-rowcount."
      option :row_count, :integer, doc: "The total rows across every page, for aria-rowcount; -1 when row_index_start: is set alone."
      option :empty_row, :boolean, default: true,
                                   doc: "With an empty rows:, a row holding the empty state; false leaves the body empty."
      option :sort, ActiveModel::Type::Value.new,
             doc: "The sort at load: { key: :name, direction: :ascending | :descending }, or a list of them (the first " \
                  "sorts, the rest break ties). The rows are sorted here; the heading wears aria-sort and its glyph."
      option :allow_unsorted, :boolean, default: true,
                                        doc: "A sorted column's third press clears the sort (the rows' own order); " \
                                             "false cycles ascending and descending."
      option :multi_sort, :boolean, default: false,
                                    doc: "Shift and a press adds a column as a tie-breaker; each sorted heading shows its rank."
      option :selection, :boolean, default: false,
                                   doc: "A leading column of boxes, select-all (checked, mixed or clear) in its heading."
      option :selected, ActiveModel::Type::Value.new, doc: "The keys selected at load: id_key:'s values, as strings."
      option :selectable, ActiveModel::Type::Value.new,
             doc: "A proc: a row it answers false for has no box and stays out of select-all."
      option :selection_highlight, :boolean, default: true,
                                             doc: "false keeps a selected row's wash off; aria-selected and data-selected stay."
      option :row_label, ActiveModel::Type::Value.new,
             doc: "Each row's name for its box (\"Select Alice\") and chevron (\"Expand Alice\"): a key (:name) or a proc."
      option :expanded, ActiveModel::Type::Value.new, doc: "With table.expanded_row: the keys whose panel is open at load."
      option :row_status, ActiveModel::Type::Value.new,
             doc: "A proc answering a row's status ({ color: :accent, label: \"Unread\" }, { status: :error, label: }, " \
                  "{ icon: :flag, color: :orange, label: }) or nil: a 28px gutter before the box column with its dot or icon."
      option :group_by, ActiveModel::Type::Value.new,
             doc: "Groups the rows under a header row each: a key or a proc, or a hash of named groupings " \
                  "({ status: :status, owner: ->(row) { } }) the browser switches between with --group-by."
      option :grouping, ActiveModel::Type::Value.new, doc: "With a hash group_by:, the grouping drawn at load (its first otherwise)."
      option :group_order, ActiveModel::Type::Value.new,
             doc: "The groups' order: a list of group keys (the rest follow in the rows' order), or a hash of lists by grouping."
      option :collapsed_groups, ActiveModel::Type::Value.new, doc: "The group keys folded at load: their rows are drawn hidden."
      option :sticky_columns, ActiveModel::Type::Value.new,
             doc: "Pins columns while the region scrolls sideways: { start: [:name], end: [:status] }. Every column " \
                  "before a start key (the box column too) and after an end key pins with it."
      option :row_filter, ActiveModel::Type::Value.new,
             doc: "A proc: rows it answers false for are drawn hidden; true wires the --filter command with every row shown."
      option :hidden_columns, ActiveModel::Type::Value.new,
             doc: "The column keys hidden at load; set (even to []) to let --hide-columns hide and show columns in the browser."

      validates :density, inclusion: { in: DENSITIES }
      validates :dividers, inclusion: { in: DIVIDERS }
      validates :vertical_align, inclusion: { in: VERTICAL_ALIGNS }
      validates :text_overflow, inclusion: { in: TEXT_OVERFLOWS }

      renders_one :empty_state, doc: "What an empty rows: shows in place of the compact \"No data\" empty state."

      part "astryx-component-table", "The scroll region: a group named after the table, scrolling sideways, around Poetry's table",
           states: {
             "data-density" => { condition: "always", values: DENSITIES.map(&:to_s) },
             "data-dividers" => { condition: "always", values: DIVIDERS.map(&:to_s) },
             "data-striped" => "set when striped: is true",
             "data-hover" => "set when hover: is true",
             "data-vertical-align" => { condition: "always", values: VERTICAL_ALIGNS.map(&:to_s) },
             "data-text-overflow" => { condition: "always", values: TEXT_OVERFLOWS.map(&:to_s) },
             "data-layout" => { condition: "always: fixed with rows:, auto when the block composes the sections", values: %w[fixed auto] },
             "data-scrollable" => "set by the controller while the table is wider than the region (with tabindex=\"0\")",
             "data-scroll-start" => "set by the controller while content is hidden past the start edge",
             "data-scroll-end" => "set by the controller while content is hidden past the end edge",
             "data-astryx-component-table-widths" => "set when columns have widths: the name the widths' <style> block is scoped to",
             "data-selection" => "set when selection: is true",
             "data-selected-count" => "with selection:, how many rows are selected, kept current by the controller",
             "data-selection-highlight" => { condition: "set when selection_highlight: is false", values: %w[false] },
             "data-expansion" => "set when table.expanded_row declares panels",
             "data-row-status" => "set when row_status: adds the status gutter",
             "data-grouped" => "set when group_by: groups the rows",
             "data-grouping" => "with group_by:, the grouping drawn (default for a single one), kept current by --group-by",
             "data-filterable" => "set when row_filter: wires --filter",
             "data-sticky-start" => "set when sticky_columns: pins columns to the start edge",
             "data-sticky-end" => "set when sticky_columns: pins columns to the end edge",
             "data-columns" => "set when hidden_columns: lets --hide-columns hide and show columns"
           }
      part "astryx-component-table-empty", "The row holding the empty state when rows: is empty"
      part "astryx-component-table-sort", "A sortable heading's row: the label, the Sort button and, with multi_sort:, the rank",
           states: {
             "data-direction" => { condition: "set while the column sorts", values: SORT_DIRECTIONS },
             "data-align" => { condition: "set when the column has align:", values: ALIGNS.map(&:to_s) }
           }
      part "astryx-component-table-sort-label", "The heading's label, which names its Sort button and its <th>"
      part "astryx-component-table-sort-rank", "With multi_sort:, the column's place among the sorted columns"
      part "astryx-component-table-select", "The selection column's cell content: a box, centred"
      part "astryx-component-table-expansion-heading", "The chevron column's heading, for assistive technology only"
      part "astryx-component-table-toggle", "A row's chevron button: aria-expanded, aria-controls its panel"
      part "astryx-component-table-panel", "A row's detail panel row (data-expansion-panel), hidden while the row is closed"
      part "astryx-component-table-panel-cell", "The panel's one cell across every column"
      part "astryx-component-table-heading", "A heading with seats: header_before:, the label (or sort row), then header_after:"
      part "astryx-component-table-heading-label", "The heading's label, or its sort row, inside a heading with seats"
      part "astryx-component-table-heading-after", "header_after:'s controls, after the label or the Sort button"
      part "astryx-component-table-heading-below", "header_below:'s controls, under the heading's row"
      part "astryx-component-table-group-cell", "A group header row's one cell across every column"
      part "astryx-component-table-group", "A group header's chevron and label, held at the start edge while the region scrolls"
      part "astryx-component-table-group-toggle", "A group header's chevron button: aria-expanded, named for its group"
      part "astryx-component-table-group-label", "The default group label: the group's key and its count"
      part "astryx-component-table-group-count", "The default label's count, (n); the number is [data-astryx-component-table-group-count]"
      part "astryx-component-table-status", "A row status's dot or icon: role img, named by its label, its tooltip's trigger",
           states: { "data-color" => { condition: "always", values: STATUS_COLORS } }

      # Reads the block first: it declares the columns and hooks, or
      # composes the sections.
      # @api private
      def before_render
        @sections = content
        return unless children? && @sections.blank?

        raise ArgumentError, "astryx_component_table needs rows: or the table's sections in its block"
      end

      # The region, the widths' <style> block inside it, then the table.
      # @api private
      def call
        element_tag(:div, safe_join([ widths_style, table_tag ].compact), **root_attributes)
      end

      # Adds a column. Without a block its cells show the row's value at key
      # as text; with one, the block renders each cell from the row. Other
      # options are kept on the column for an item that builds on it.
      #
      # @param key [Symbol, String] the hash key or method a cell reads, and the column's name
      # @param header [String, ActiveSupport::SafeBuffer, nil] the heading; the key when nil
      # @param width [Width, Hash, nil] table.proportional(n, min_width:), table.pixel(n),
      #   or { proportional: n, min_width: } / { pixel: n }
      # @param align [Symbol, nil] :start, :center or :end, for the heading and the cells
      # @param sortable [Boolean, String, Symbol, Hash] true sorts by the column's key; a key
      #   (or { sort_key: }) sorts by that key instead
      # @param sort_value [#call, nil] the value a row compares by (a number or text); the
      #   row's value at the sort key when nil
      # @param header_attributes [Hash, nil] attributes for the column's <th>
      # @param header_before [String, nil] markup before the heading's label, on its line (an expand-all chevron)
      # @param header_after [String, nil] markup after the label, or after the Sort button (a filter trigger)
      # @param header_overlay [String, nil] markup laid over the cell, which it is positioned against (a resize handle)
      # @param header_below [String, nil] markup under the heading's line (an inline filter)
      # @return [nil] the column renders with the table
      def column(key:, header: nil, width: nil, align: nil, sortable: false, sort_value: nil, header_attributes: nil,
                 header_before: nil, header_after: nil, header_overlay: nil, header_below: nil, **options, &block)
        seats = { before: header_before, after: header_after, overlay: header_overlay, below: header_below }.compact_blank
        columns << build_column(key: key.to_s, header: header, width: read_width(width), align: read_align(align),
                                options: options.freeze, renderer: block, sort_key: read_sortable(sortable, key),
                                sort_value: sort_value, header_attributes: header_attributes.to_h, seats: seats.freeze)
        nil
      end

      # Draws each group header's label from the block (group key, row
      # count, whether it is folded, the grouping's name) in place of the
      # key and its count; the chevron stays the table's. A count the
      # browser should keep current goes in an element carrying
      # data-astryx-component-table-group-count.
      # @return [nil]
      def group_header(&block)
        @group_header = block
        nil
      end

      # Gives the rows a detail panel: a leading column of chevrons, and
      # under each row the predicate answers true for (every row without
      # one) a panel row the block renders, hidden until its chevron opens
      # it. Custom rows have none.
      #
      # @param expandable [#call, nil] answers true for a row that has a panel
      # @return [nil]
      def expanded_row(expandable = nil, &block)
        @expansion = [ expandable, block ]
        nil
      end

      # A flexible width: a share of the room the pixel columns leave, never
      # below min_width pixels (120 by default).
      # @return [Width]
      def proportional(value = 1, min_width: nil)
        min_width = DEFAULT_MIN_COLUMN_WIDTH if min_width.nil?
        return refuse("proportional(#{value.inspect[0, 20]}) is not a positive share") unless positive?(value)
        return refuse("min_width: #{min_width.inspect[0, 20]} is not a number of pixels") unless length?(min_width)

        Width.new(type: :proportional, value: value, min_width: min_width)
      end

      # A fixed width in pixels.
      # @return [Width]
      def pixel(value)
        return refuse("pixel(#{value.inspect[0, 20]}) is not a number of pixels") unless length?(value)

        Width.new(type: :pixel, value: value, min_width: nil)
      end

      # Renders the rows the predicate matches with the block's cells in
      # place of the columns' cells.
      #
      # @param predicate [#call] answers true for a row to render this way
      # @return [nil]
      def custom_row(predicate, &block)
        custom_rows << [ predicate, block ]
        nil
      end

      # Adds the attributes the block answers for each body row (row, index):
      # a hash of HTML attributes, data: and aria: nested or flat.
      # @return [nil]
      def row_attributes(&block)
        @row_hook = block
        nil
      end

      # The number of columns the table shows (hidden_columns: aside), for a
      # cell that spans them.
      # @return [Integer]
      def column_count = shown_columns.size

      # A <thead> (children mode).
      def header(**attributes, &) = table_part(:thead, "table-header", :header, captured(&), **attributes)

      # A <tbody> (children mode).
      def body(**attributes, &) = table_part(:tbody, "table-body", :body, captured(&), **attributes)

      # A <tfoot> (children mode).
      def footer(**attributes, &) = table_part(:tfoot, "table-footer", :footer, captured(&), **attributes)

      # A <tr>, in any section or a custom row.
      def row(**attributes, &) = table_part(:tr, "table-row", :row, captured(&), **attributes)

      # A heading <th>: 14/20 semibold in the muted colour, always ruled below.
      # @param align [Symbol, nil] :start, :center or :end
      def header_cell(align: nil, **attributes, &)
        table_part(:th, "table-head", :head, captured(&), **aligned(attributes, read_align(align)))
      end

      # A <td> in the table's density, dividers and alignment. colspan: :all
      # spans every column shown, and follows when --hide-columns changes them.
      # @param align [Symbol, nil] :start, :center or :end
      def cell(align: nil, **attributes, &)
        if attributes[:colspan].to_s == "all"
          attributes = attributes.merge(colspan: column_count, data: (attributes[:data] || {}).merge(astryx_component_table_span: ""))
        end
        table_part(:td, "table-cell", :cell, captured(&), **aligned(attributes, read_align(align)))
      end

      # The region's attributes: its name and role, and the table's options
      # as the stylesheet reads them.
      # @api private
      def root_attributes
        super({
          "role" => "group",
          "aria-label" => (region_label if labelled_by.blank?),
          "aria-labelledby" => labelled_by.presence,
          "data-density" => density.to_s,
          "data-dividers" => dividers.to_s,
          "data-striped" => ("" if striped),
          "data-hover" => ("" if hover),
          "data-vertical-align" => vertical_align.to_s,
          "data-text-overflow" => text_overflow.to_s,
          "data-layout" => children? ? "auto" : "fixed",
          "data-astryx-component-table-widths" => (widths_scope if widths_sheet),
          "data-selection" => ("" if selection_on?),
          "data-selected-count" => (selected_count.to_s if selection_on?),
          "data-selection-highlight" => ("false" if selection_on? && !selection_highlight),
          "data-expansion" => ("" if expansion?),
          "data-row-status" => ("" if row_status?),
          "data-grouped" => ("" if grouped?),
          "data-grouping" => (active_grouping if grouped?),
          "data-filterable" => ("" if filterable?),
          "data-sticky-start" => ("" if pinned_keys(:start).any?),
          "data-sticky-end" => ("" if pinned_keys(:end).any?),
          "data-columns" => ("" if columns_toggle?)
        }.compact)
      end

      private

      # --- the plugins' switches -------------------------------------------------

      def sortable? = resolved_columns.any?(&:sort_key)

      def selection_on? = !children? && selection

      def expansion? = !children? && !@expansion.nil?

      def row_status? = !children? && row_status.respond_to?(:call)

      def grouped? = !children? && groupings.any?

      def filterable? = !children? && !row_filter.nil? && row_filter != false

      # Columns may come and go in the browser.
      def columns_toggle? = !children? && !hidden_columns.nil?

      # A press on the table means something: a heading sorts, a chevron or a group header toggles.
      def pressable? = sortable? || expansion? || grouped?

      def plugged? = sortable? || selection_on? || expansion? || grouped? || filterable? || columns_toggle?

      def build_column(header_attributes: {}, sort_key: nil, sort_value: nil, kind: :data, seats: {}.freeze, **fields)
        Column.new(header_attributes:, sort_key:, sort_value:, kind:, seats:, **fields)
      end

      # --- columns shown, pinned and laid out ---------------------------------------

      def hidden_keys = @hidden_keys ||= Array.wrap(hidden_columns).map(&:to_s).to_set

      def column_hidden?(column) = hidden_keys.include?(column.key)

      def shown_columns = @shown_columns ||= resolved_columns.reject { |column| column_hidden?(column) }

      # sticky_columns:'s keys for an edge, as strings.
      def pinned_keys(edge)
        return [] if children? || !sticky_columns.respond_to?(:to_h)

        given = sticky_columns.to_h
        Array.wrap(given[edge] || given[edge.to_s]).map(&:to_s)
      end

      # Which edge a column is pinned to: every column up to the last start
      # key pins to the start, every column from the first end key to the end.
      def pinned_edges
        @pinned_edges ||= begin
          keys = resolved_columns.map(&:key)
          last_start = keys.rindex { |key| pinned_keys(:start).include?(key) }
          first_end = keys.index { |key| pinned_keys(:end).include?(key) }
          keys.each_with_index.to_h do |key, index|
            edge = if last_start && index <= last_start then "start"
            elsif first_end && index >= first_end then "end"
            end
            [ key, edge ]
          end
        end
      end

      def pinned_edge(column) = pinned_edges[column.key]

      # The width spec the browser lays columns out from when they come and go.
      def width_spec(column)
        width = column.width
        if width.nil? then "flexible 1 #{DEFAULT_FLEXIBLE_COLUMN_MIN_WIDTH}"
        elsif width.type == :pixel then "pixel #{number(width.value)}"
        else "proportional #{number(width.value)} #{number(floor_of(width))}"
        end
      end

      def read_sortable(sortable, key)
        case sortable
        when true then key.to_s
        when String, Symbol then sortable.to_s.presence
        when Hash then (sortable[:sort_key] || sortable["sort_key"] || key).to_s
        end
      end

      # The status gutter, then the selection and chevron columns, which the
      # plugins put before the host's.
      def leading_columns
        list = []
        list << build_column(key: ROW_STATUS_KEY, header: nil, width: Width.new(type: :pixel, value: ROW_STATUS_WIDTH, min_width: nil),
                             align: nil, options: {}.freeze, renderer: nil, kind: :row_status) if row_status?
        list << build_column(key: SELECTION_KEY, header: nil, width: Width.new(type: :pixel, value: SELECTION_WIDTH, min_width: nil),
                             align: nil, options: {}.freeze, renderer: nil, kind: :selection) if selection_on?
        list << build_column(key: EXPANSION_KEY, header: nil, width: Width.new(type: :pixel, value: EXPANSION_WIDTH, min_width: nil),
                             align: nil, options: {}.freeze, renderer: nil, kind: :expansion) if expansion?
        list
      end

      # --- sorting -------------------------------------------------------------------

      # The sort at load as the browser reads it: [{ "sortKey", "direction" }].
      def sort_entries
        @sort_entries ||= Array.wrap(sort).filter_map do |entry|
          given = entry.respond_to?(:to_h) ? entry.to_h.transform_keys(&:to_sym) : {}
          key = (given[:key] || given[:sort_key] || given[:sortKey]).to_s
          next if key.empty?

          direction = (given[:direction] || :ascending).to_s
          next refuse("sort: direction #{direction.inspect[0, 20]} is not :ascending or :descending") unless SORT_DIRECTIONS.include?(direction)

          { "sortKey" => key, "direction" => direction }
        end
      end

      def sort_json = sort_entries.to_json

      def allow_unsorted_text = allow_unsorted.to_s

      def multi_sort_text = multi_sort.to_s

      # The words the controller writes: what a Sort button's next press
      # does, and a column's rank among several.
      def words_json
        {
          ascending: t("community.astryx_component_table.sort_ascending", default: "Sort ascending"),
          descending: t("community.astryx_component_table.sort_descending", default: "Sort descending"),
          clear: t("community.astryx_component_table.sort_clear", default: "Clear sort"),
          priority: t("community.astryx_component_table.sort_priority", rank: "%{rank}", total: "%{total}",
                                                                        default: "Priority %{rank} of %{total}")
        }.to_json
      end

      def sort_direction_of(key) = sort_entries.find { |entry| entry["sortKey"] == key }&.fetch("direction")

      # A column's place among several sorted columns (from 1), with multi_sort:.
      def sort_rank_of(key)
        return unless multi_sort && sort_entries.size > 1

        index = sort_entries.index { |entry| entry["sortKey"] == key }
        index && index + 1
      end

      # What the next press on a heading does, in the original's cycle.
      def next_sort_words(direction)
        if direction.nil?
          t("community.astryx_component_table.sort_ascending", default: "Sort ascending")
        elsif direction == "ascending"
          t("community.astryx_component_table.sort_descending", default: "Sort descending")
        elsif allow_unsorted
          t("community.astryx_component_table.sort_clear", default: "Clear sort")
        else
          t("community.astryx_component_table.sort_ascending", default: "Sort ascending")
        end
      end

      # The rows in the load's sort, each with its own place among rows:
      # (the order "unsorted" goes back to). Ties keep that order.
      def display_rows
        @display_rows ||= begin
          indexed = rows_list.each_with_index.to_a
          if sort_entries.empty?
            indexed
          else
            signs = sort_entries.map { |entry| entry["direction"] == "descending" ? -1 : 1 }
            values = indexed.map { |row, _| sort_entries.map { |entry| sort_text(sort_value_for_key(row, entry["sortKey"])) } }
            order = (0...indexed.size).to_a.sort do |left, right|
              compared = 0
              signs.each_with_index do |sign, place|
                compared = compare_sort(values[left][place], values[right][place]) * sign
                break unless compared.zero?
              end
              compared.zero? ? left <=> right : compared
            end
            order.map { |place| indexed[place] }
          end
        end
      end

      # A row's sort value for a key: the first column sorting by it
      # answers (its sort_value:, else the row's value at the key).
      def sort_value_for_key(row, key)
        column = resolved_columns.find { |candidate| candidate.sort_key == key }
        column ? sort_value_of(column, row) : value_of(row, key)
      end

      def sort_value_of(column, row)
        column.sort_value ? column.sort_value.call(row) : value_of(row, column.sort_key)
      end

      # A sort value as the browser reads it: text, a number as text, or
      # nil for a missing one (nil, NaN), which sorts last going up.
      def sort_text(value)
        case value
        when nil then nil
        when String then value
        when Symbol, Integer, true, false then value.to_s
        when Float then value.nan? ? nil : number_text(value)
        when Numeric then value.respond_to?(:to_f) ? number_text(value.to_f) : value.to_s
        when DateTime, Time, ActiveSupport::TimeWithZone then value.to_time.utc.iso8601(3)
        when Date then value.iso8601
        else ""
        end
      end

      def number_text(value)
        return value.to_s unless value.finite?

        value == value.to_i ? value.to_i.to_s : value.to_s
      end

      # The original's comparison, which the controller repeats: a missing
      # value after any other, two numbers by size, text with its digits
      # read as numbers and case and accents set aside.
      def compare_sort(left, right)
        return 0 if left.nil? && right.nil?
        return 1 if left.nil?
        return -1 if right.nil?
        return left.to_f <=> right.to_f if SORT_NUMBER.match?(left) && SORT_NUMBER.match?(right)

        natural_compare(left, right)
      end

      def natural_compare(left, right)
        a = left.scan(/\d+|\D+/)
        b = right.scan(/\d+|\D+/)
        a.zip(b).each do |x, y|
          return 1 if y.nil?

          compared = if x.match?(/\A\d/) && y.match?(/\A\d/) then x.to_i <=> y.to_i
          else folded(x) <=> folded(y)
          end
          return compared unless compared.zero?
        end
        a.size <=> b.size
      end

      def folded(text) = text.unicode_normalize(:nfkd).gsub(/\p{Mn}/, "").downcase

      # The sortable header control: the label, its Sort button and, with
      # multi_sort:, the rank. The button and the <th> are named by the
      # label; the button is described by what its next press does.
      def sort_heading(column, heading, index)
        base = "#{instance_id}-sort-#{index}"
        direction = sort_direction_of(column.sort_key)
        rank = sort_rank_of(column.sort_key)
        described = [ "#{base}-next", ("#{base}-priority" if rank) ].compact.join(" ")
        # Named by the label alone (aria-labelledby), as the original's is:
        # no aria-label of its own, so markup in a heading never reaches the
        # name. Not an icon size, which would demand one; the stylesheet
        # draws its 20px box.
        button = Poetry::Ui::Button::Component.new(
          variant: :ghost, size: :sm,
          class: "astryx-component-table-sort-button",
          aria: { labelledby: "#{base}-label", describedby: described }, data: { astryx_component_table_sort_button: "" }
        )
        parts = [
          content_tag(:span, next_sort_words(direction), id: "#{base}-next", hidden: true),
          (content_tag(:span, (priority_words(rank) if rank), id: "#{base}-priority", hidden: true) if multi_sort),
          content_tag(:span, heading, id: "#{base}-label", **element_attributes(:sort_label)),
          render(button) { sort_glyphs },
          (content_tag(:span, rank.to_s, **element_attributes(:sort_rank, { "aria-hidden" => "true" })) if multi_sort)
        ]
        content_tag(:div, safe_join(parts.compact),
                    **element_attributes(:sort, { "data-direction" => direction, "data-align" => column.align&.to_s }))
      end

      def priority_words(rank)
        t("community.astryx_component_table.sort_priority", rank:, total: sort_entries.size,
                                                            default: "Priority %{rank} of %{total}")
      end

      # The three glyphs; the stylesheet shows the one for the direction.
      def sort_glyphs
        safe_join(%w[none ascending descending].zip(%i[arrow-up-down arrow-up arrow-down]).map do |state, name|
          render(Poetry::Ui::Icon::Component.new(name:, class: "astryx-component-table-sort-#{state}"))
        end)
      end

      # --- selection and expansion ---------------------------------------------------

      # A row's key in the events and commands: id_key:'s value, else its
      # place among rows:.
      def row_name(row, index) = (row_key(row) || index).to_s

      def selected_keys = @selected_keys ||= Array.wrap(selected).map(&:to_s).to_set

      def expanded_keys = @expanded_keys ||= Array.wrap(expanded).map(&:to_s).to_set

      def selectable_row?(row) = selectable.respond_to?(:call) ? selectable.call(row) != false : true

      def expandable_row?(row)
        predicate = @expansion&.first
        predicate.respond_to?(:call) ? (predicate.call(row) ? true : false) : true
      end

      def custom_row_for(row) = custom_rows.find { |predicate, _| predicate.call(row) }

      # The rows that carry a box: selectable, and not custom.
      def boxed_rows = @boxed_rows ||= display_rows.select { |row, _| custom_row_for(row).nil? && selectable_row?(row) }

      def selected_count = boxed_rows.count { |row, index| selected_keys.include?(row_name(row, index)) }

      # Select-all's state over the rows shown (a filter or a folded group
      # hides the rest): checked when every one is, mixed when some are.
      def select_all_state
        shown = boxed_rows.reject { |row, _| drawn_hidden?(row) }
        count = shown.count { |row, index| selected_keys.include?(row_name(row, index)) }
        return false if count.zero?

        count == shown.size ? true : :indeterminate
      end

      # --- row status ----------------------------------------------------------------

      def row_status_heading(**extra)
        words = t("community.astryx_component_table.row_status", default: "Row status")
        table_part(:th, "table-head", :head, content_tag(:span, words, class: "sr-only"),
                   **{ scope: "col", data: { column_key: ROW_STATUS_KEY } }.deep_merge(extra))
      end

      # A row's status: a dot in its colour, or an icon (the semantic
      # status's, or the one given), named by its label and showing it in a
      # tooltip. Nothing for a row without one.
      def row_status_mark(row)
        status = row_status.call(row)
        return "" unless status.respond_to?(:to_h)

        status = status.to_h.transform_keys(&:to_sym)
        label = status[:label].to_s
        semantic = status[:status].to_s.presence_in(STATUS_ICONS.keys)
        color = semantic || status[:color].to_s.presence_in(STATUS_COLORS)
        return "" if color.nil?

        icon = semantic ? STATUS_ICONS[semantic] : status[:icon].presence
        mark = icon ? render(Poetry::Ui::Icon::Component.new(name: icon.to_sym)) : ""
        own = element_attributes(:status, { "role" => "img", "aria-label" => label.presence, "data-color" => color,
                                            "data-icon" => ("" if icon) }.compact)
        return content_tag(:span, mark, **own) if label.blank?

        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200, class: "contents",
                                                  content_class: "astryx-component-tooltip")) do |tip|
          tip.with_trigger(compose: true) do |wiring|
            content_tag(:span, mark, **Poetry::Core::HTML::Attributes.merged(own.except("data-slot"), wiring).symbolize_keys)
          end
          label
        end
      end

      def label_of(row)
        return if row_label.nil?

        text = row_label.respond_to?(:call) ? row_label.call(row) : value_of(row, row_label.to_s)
        text.to_s.strip.presence
      end

      def selection_heading(**extra)
        box = render(Community::AstryxComponentCheckboxInput::Component.new(
          id: "#{instance_id}-select-all", label: t("community.astryx_component_table.select_all_rows", default: "Select all rows"),
          label_hidden: true, size: :sm, checked: select_all_state,
          checkbox_attributes: { data: { astryx_component_table_select_all: "" } }
        ))
        table_part(:th, "table-head", :head, content_tag(:div, box, **element_attributes(:select)),
                   **{ scope: "col", data: { column_key: SELECTION_KEY } }.deep_merge(extra))
      end

      def selection_box(row, index)
        return "" unless selectable_row?(row)

        name = row_name(row, index)
        label = label_of(row)
        words = if label then t("community.astryx_component_table.select_row_named", label:, default: "Select %{label}")
        else t("community.astryx_component_table.select_row", default: "Select row")
        end
        box = render(Community::AstryxComponentCheckboxInput::Component.new(
          id: "#{instance_id}-select-#{index}", label: words, label_hidden: true, size: :sm,
          checked: selected_keys.include?(name), checkbox_attributes: { data: { astryx_component_table_select: name } }
        ))
        content_tag(:div, box, **element_attributes(:select))
      end

      def expansion_heading(**extra)
        words = t("community.astryx_component_table.row_expansion", default: "Row expansion")
        table_part(:th, "table-head", :head, content_tag(:span, words, **element_attributes(:expansion_heading)),
                   **{ scope: "col", data: { column_key: EXPANSION_KEY } }.deep_merge(extra))
      end

      # A row's chevron: named by what it does to this row, and pointing at
      # the panel it opens.
      def toggle_button(row, index, open)
        label = label_of(row)
        expand = label ? t("community.astryx_component_table.expand_row_named", label:, default: "Expand %{label}") : t("community.astryx_component_table.expand_row", default: "Expand row")
        collapse = label ? t("community.astryx_component_table.collapse_row_named", label:, default: "Collapse %{label}") : t("community.astryx_component_table.collapse_row", default: "Collapse row")
        glyph = render(Poetry::Ui::Icon::Component.new(name: :"chevron-right"))
        content_tag(:button, glyph, type: "button", **element_attributes(:toggle, {
          "aria-expanded" => open.to_s, "aria-controls" => panel_id(index), "aria-label" => open ? collapse : expand,
          "data-astryx-component-table-toggle" => row_name(row, index),
          "data-expand-label" => expand, "data-collapse-label" => collapse
        }))
      end

      def panel_id(index) = "#{instance_id}-panel-#{index}"

      # The panel row under a row: one cell across every column shown,
      # hidden while its row is closed or hidden.
      def panel_row(row, index, open)
        cell = content_tag(:td, block_output(@expansion.last, row), colspan: column_count,
                                                                    **element_attributes(:panel_cell, { "data-astryx-component-table-span" => "" }))
        content_tag(:tr, cell, id: panel_id(index), hidden: !open || drawn_hidden?(row),
                               **element_attributes(:panel, { "data-expansion-panel" => "" }))
      end

      # --- grouping and filtering -----------------------------------------------------

      # The groupings by name: a single group_by: is the one "default".
      def groupings
        @groupings ||= case group_by
        when nil, false then {}
        when Hash then group_by.to_h { |name, by| [ name.to_s, by ] }
        else { DEFAULT_GROUPING => group_by }
        end
      end

      def active_grouping
        @active_grouping ||= grouping.to_s.presence_in(groupings.keys) || groupings.keys.first
      end

      # A row's group key in a grouping, as text.
      def group_of(row, name)
        by = groupings[name]
        (by.respond_to?(:call) ? by.call(row) : value_of(row, by.to_s)).to_s
      end

      def collapsed_keys = @collapsed_keys ||= Array.wrap(collapsed_groups).map(&:to_s).to_set

      def order_for(name)
        given = group_order.is_a?(Hash) ? (group_order[name] || group_order[name.to_sym]) : group_order
        Array.wrap(given).map(&:to_s)
      end

      # A grouping's groups in order, each with its rows in the load's
      # sort: group_order: first, the rest in the order rows: meets them.
      def groups_for(name)
        @groups_for ||= {}
        @groups_for[name] ||= begin
          members = display_rows.group_by { |row, _| group_of(row, name) }
          seen = rows_list.map { |row| group_of(row, name) }.uniq
          order = order_for(name)
          keys = order.select { |key| members.key?(key) } + seen.reject { |key| order.include?(key) }
          keys.map { |key| [ key, members[key] ] }
        end
      end

      # A row's keys in every grouping, for the browser's --group-by.
      def groups_json(row) = groupings.keys.to_h { |name| [ name, group_of(row, name) ] }.to_json

      def row_shown?(row) = !filterable? || !row_filter.respond_to?(:call) || row_filter.call(row) != false

      def group_collapsed?(row) = grouped? && collapsed_keys.include?(group_of(row, active_grouping))

      # Drawn hidden: filtered out, or in a folded group.
      def drawn_hidden?(row) = !row_shown?(row) || group_collapsed?(row)

      # The body when the rows are grouped: each group's header row, then
      # its rows; every other grouping's headers wait hidden at the end.
      def grouped_body
        parts = []
        place = 0
        groups_for(active_grouping).each do |key, members|
          shown = members.count { |row, _| row_shown?(row) }
          parts << group_header_row(active_grouping, key, shown, collapsed_keys.include?(key), hidden: shown.zero?)
          members.each do |row, index|
            parts << body_row(row, index, place)
            place += 1
          end
        end
        (groupings.keys - [ active_grouping ]).each do |name|
          groups_for(name).each do |key, members|
            parts << group_header_row(name, key, members.count { |row, _| row_shown?(row) }, false, hidden: true)
          end
        end
        safe_join(parts)
      end

      # A group header row: one cell across the columns holding the chevron
      # (named for what it does to the group) and the label, the group's
      # key and its count, or the host's group_header block.
      def group_header_row(name, key, count, collapsed, hidden:)
        expand = t("community.astryx_component_table.expand_group", group: key, default: "Expand group %{group}")
        collapse = t("community.astryx_component_table.collapse_group", group: key, default: "Collapse group %{group}")
        glyph = render(Poetry::Ui::Icon::Component.new(name: :"chevron-right"))
        toggle = content_tag(:button, glyph, type: "button", **element_attributes(:group_toggle, {
          "aria-expanded" => (!collapsed).to_s, "aria-label" => collapsed ? expand : collapse,
          "data-expand-label" => expand, "data-collapse-label" => collapse
        }))
        label = if @group_header
                  block_output(@group_header, key, count, collapsed, name)
        else
                  number = content_tag(:span, count.to_s, data: { astryx_component_table_group_count: "" })
                  content_tag(:span, safe_join([ key, " ", content_tag(:span, safe_join([ "(", number, ")" ]), **element_attributes(:group_count)) ]),
                              **element_attributes(:group_label))
        end
        inner = content_tag(:span, safe_join([ toggle, label ]), **element_attributes(:group, { "data-custom" => ("" if @group_header) }.compact))
        cell = content_tag(:td, inner, colspan: column_count, **element_attributes(:group_cell, { "data-astryx-component-table-span" => "" }))
        table_part(:tr, "table-row", :row, cell, hidden: hidden || nil,
                                                  data: { group_header: "", grouping: name, group: key, collapsed: ("" if collapsed) }.compact)
      end

      # The row an all-hiding filter shows: the empty state across the columns.
      def filter_empty_row
        return unless filterable? && empty_row && rows_list.any?

        state = empty_state? ? empty_state.to_s : default_empty_state
        cell = content_tag(:td, state, colspan: [ column_count, 1 ].max, data: { astryx_component_table_span: "" })
        content_tag(:tr, cell, hidden: rows_list.any? { |row| row_shown?(row) } || nil,
                               **element_attributes(:empty, { "data-filter-empty" => "" }))
      end

      def instance_id = @instance_id ||= poetry_instance_id("astryx-component-table")

      def columns = @columns ||= []

      def custom_rows = @custom_rows ||= []

      def children? = rows.nil?

      def rows_list
        @rows_list ||= if rows.respond_to?(:to_ary) then rows.to_ary
        elsif rows.respond_to?(:to_a) && !rows.is_a?(Hash) then rows.to_a
        else Array(rows)
        end
      end

      def region_label = label.presence || t("community.astryx_component_table.label", default: "Table")

      def no_data_text = t("community.astryx_component_table.no_data", default: "No data")

      # The plugins' leading columns, then the columns declared, or read
      # from the rows when none were.
      def resolved_columns
        return [] if children?

        @resolved_columns ||= [ *leading_columns, *(columns.presence || generate_columns) ]
      end

      # Poetry's table inside the region: its container and <table>, named
      # like the region, with the sections.
      def table_tag
        aria = { label: label.presence, labelledby: labelled_by.presence, rowcount: aria_row_count }.compact
        render(Poetry::Ui::Table::Component.new(aria: aria)) do
          children? ? @sections : safe_join([ header_section, body_section ].compact)
        end
      end

      def aria_indexing? = !children? && (!row_index_start.nil? || !row_count.nil?)

      def aria_row_count = (row_count || -1 if aria_indexing?)

      def header_section
        return if resolved_columns.empty?

        cells = resolved_columns.each_with_index.map { |column, index| header_cell_for(column, index) }
        table_part(:thead, "table-header", :header, table_part(:tr, "table-row", :row, safe_join(cells)))
      end

      # A heading: the column's key when it has none, with its text as a
      # title while text wraps. A sortable one holds the sort control,
      # carries its sort key and, while it sorts, aria-sort; the host's
      # header_attributes: go over what the table writes.
      def header_cell_for(column, index)
        return selection_heading(**column_attributes(column, heading: true)) if column.kind == :selection
        return expansion_heading(**column_attributes(column, heading: true)) if column.kind == :expansion
        return row_status_heading(**column_attributes(column, heading: true)) if column.kind == :row_status

        heading = column.header.nil? ? column.key : column.header
        attrs = { scope: "col", data: { column_key: column.key } }.deep_merge(column_attributes(column, heading: true))
        attrs[:title] = heading if text_overflow == :wrap && heading.is_a?(String) && !heading.html_safe? && heading.present?
        host = column.header_attributes.to_h.deep_symbolize_keys
        named = host[:"aria-label"] || host[:"aria-labelledby"] || host.dig(:aria, :label) || host.dig(:aria, :labelledby)
        content = heading
        if column.sort_key
          attrs[:data][:sort_key] = column.sort_key
          aria = { sort: sort_direction_of(column.sort_key) }
          aria[:labelledby] = "#{instance_id}-sort-#{index}-label" unless named
          attrs[:aria] = aria.compact
          content = sort_heading(column, heading, index)
        end
        if column.seats.any?
          label_id = "#{instance_id}-heading-#{index}" unless column.sort_key
          attrs[:aria] = (attrs[:aria] || {}).merge(labelledby: label_id) if label_id && !named
          attrs[:data][:has_overlay] = "" if column.seats[:overlay]
          content = seated_heading(column, content, label_id)
        end
        table_part(:th, "table-head", :head, content, **with_host(aligned(attrs, column.align), host))
      end

      # A heading with seats, as the original's header cell slots: before
      # the label on its line, the label (or the sort row), after it the
      # host's controls; then what lies over the cell and what sits below.
      def seated_heading(column, content, label_id)
        seats = column.seats
        label = content_tag(:span, content, **element_attributes(:heading_label, { "id" => label_id }.compact))
        after = (content_tag(:span, seats[:after], **element_attributes(:heading_after)) if seats[:after])
        line = content_tag(:div, safe_join([ seats[:before], label, after ].compact),
                           **element_attributes(:heading, { "data-align" => column.align&.to_s }.compact))
        below = (content_tag(:div, seats[:below], **element_attributes(:heading_below)) if seats[:below])
        safe_join([ line, seats[:overlay], below ].compact)
      end

      # What a column's cells all carry: hidden while the column is, the
      # edge it is pinned to, and (where columns come and go) the width the
      # browser lays the heading out from.
      def column_attributes(column, heading: false)
        data = { pinned: pinned_edge(column) }
        data[:astryx_component_table_width] = width_spec(column) if heading && columns_toggle?
        { hidden: (true if column_hidden?(column)), data: data.compact }.compact
      end

      # The host's attributes over the table's: classes join, data and
      # aria merge.
      def with_host(attrs, host)
        return attrs if host.empty?

        classes = [ attrs[:class], host[:class] ].compact.join(" ").presence
        merged = attrs.deep_merge(host.except(:class))
        classes ? merged.merge(class: classes) : merged
      end

      def body_section
        inner = if rows_list.empty?
                  empty_row_tag
        elsif grouped?
                  safe_join([ grouped_body, filter_empty_row ].compact)
        else
                  safe_join([ *display_rows.each_with_index.map { |(row, index), place| body_row(row, index, place) },
                              filter_empty_row ].compact)
        end
        table_part(:tbody, "table-body", :body, inner || "")
      end

      # A body row (index: its place among rows:, place: where it shows),
      # then its detail panel when it has one. A sortable table writes each
      # row's own place (data-row-order) for the order "unsorted" restores,
      # and a custom row's sort values, since its cells are its own.
      def body_row(row, index, place = index)
        attrs = { data: {} }
        key = row_key(row)
        attrs[:data][:key] = key unless key.nil?
        attrs[:aria] = { rowindex: (row_index_start || 1) + place } if aria_indexing?
        custom = custom_row_for(row)
        name = row_name(row, index)
        attrs[:data][:row_order] = index if sortable? || grouped?
        attrs[:data][:astryx_component_table_sort_values] = custom_sort_values(row) if custom && sortable?
        if selection_on? && !custom && selectable_row?(row) && selected_keys.include?(name)
          attrs[:data][:selected] = "true"
          attrs[:aria] = (attrs[:aria] || {}).merge(selected: "true")
        end
        panel = expansion? && !custom && expandable_row?(row)
        open = panel && expanded_keys.include?(name)
        attrs[:data][:expanded] = "" if open
        if grouped?
          attrs[:data][:group] = group_of(row, active_grouping)
          attrs[:data][:astryx_component_table_groups] = groups_json(row) if groupings.size > 1
        end
        attrs[:data][:astryx_component_table_filtered] = "" unless row_shown?(row)
        attrs[:hidden] = true if drawn_hidden?(row)
        attrs.delete(:data) if attrs[:data].empty?
        attrs = attrs.deep_merge(@row_hook.call(row, place).to_h.deep_symbolize_keys) if @row_hook
        inner = if custom then block_output(custom.last, row)
        else safe_join(resolved_columns.map { |column| body_cell(column, row, index, panel ? open : nil) })
        end
        tr = table_part(:tr, "table-row", :row, inner, **attrs)
        panel ? safe_join([ tr, panel_row(row, index, open) ]) : tr
      end

      # A cell: its column's key, and a sortable column's sort value; the
      # plugins' columns hold the row's box or chevron.
      def body_cell(column, row, index, open)
        attrs = { data: { column_key: column.key } }.deep_merge(column_attributes(column))
        content = case column.kind
        when :selection then selection_box(row, index)
        when :expansion then open.nil? ? "" : toggle_button(row, index, open)
        when :row_status then row_status_mark(row)
        else
                    value = sort_text(sort_value_of(column, row)) if column.sort_key
                    attrs[:data][:sort_value] = value unless value.nil?
                    cell_content(column, row)
        end
        table_part(:td, "table-cell", :cell, content, **aligned(attrs, column.align))
      end

      # A custom row's values for every sort key, as JSON.
      def custom_sort_values(row)
        keys = resolved_columns.filter_map(&:sort_key).uniq
        keys.to_h { |key| [ key, sort_text(sort_value_for_key(row, key)) ] }.compact.to_json
      end

      # The column's block, or the row's value as text; cut to one line with
      # the full-text tooltip when text truncates.
      def cell_content(column, row)
        return block_output(column.renderer, row) if column.renderer

        text = text_of(value_of(row, column.key))
        return text unless text_overflow == :truncate && text.present?

        render(Community::AstryxComponentText::Component.new(type: :body, max_lines: 1)) { text }
      end

      # The empty state across every column: the compact "No data" unless
      # with_empty_state gives other content; nothing with empty_row: false.
      def empty_row_tag
        return unless empty_row

        state = empty_state? ? empty_state.to_s : default_empty_state
        cell = content_tag(:td, state, colspan: [ column_count, 1 ].max, data: { astryx_component_table_span: ("" if columns_toggle?) }.compact)
        content_tag(:tr, cell, **element_attributes(:empty))
      end

      def default_empty_state
        empty = Poetry::Ui::Empty::Component.new(class: "astryx-component-empty-state-compact")
        content_tag(:div, render(empty) { |state| state.with_title { no_data_text } }, class: "astryx-component-empty-state")
      end

      # One of Poetry's table parts: its element, its data-slot and the
      # classes its style gives it, under the caller's attributes.
      def table_part(tag_name, slot, element, inner, **attributes)
        classes = [ Poetry::Ui::Table::Style.css(element), attributes.delete(:class) ].compact.join(" ")
        data = { slot: slot }.merge(attributes.delete(:data) || {})
        content_tag(tag_name, inner, **attributes, class: classes, data: data)
      end

      def aligned(attributes, align)
        return attributes if align.nil?

        attributes.merge(data: (attributes[:data] || {}).merge(align: align.to_s))
      end

      def captured(&block) = block ? helpers.capture(&block) : ""

      # A block from the host's view, called with the row: what it wrote, or
      # what it answered when it wrote nothing (a number shows as text).
      def block_output(block, *args)
        answered = nil
        written = helpers.capture do
          answered = block.call(*args)
          nil
        end
        return written if written.present?

        answered.is_a?(String) ? answered : text_of(answered)
      end

      # The value at key: a hash's (symbol or string key) or the object's method.
      def value_of(row, key)
        if row.is_a?(Hash)
          return row[key] if row.key?(key)
          return row[key.to_sym] if row.key?(key.to_sym)

          nil
        elsif row.respond_to?(key)
          row.public_send(key)
        end
      end

      # A value as the original's default cell shows it: text, numbers and
      # booleans as text, a time in ISO 8601, anything else empty.
      def text_of(value)
        case value
        when String then value
        when Symbol, Integer, Float, Rational, true, false then value.to_s
        when Numeric then value.respond_to?(:to_digits) ? value.to_digits : value.to_s
        when DateTime, Time, ActiveSupport::TimeWithZone then value.to_time.utc.iso8601(3)
        when Date then value.iso8601
        else ""
        end
      end

      def row_key(row)
        return if id_key.nil?

        key = id_key.respond_to?(:call) ? id_key.call(row) : value_of(row, id_key.to_s)
        case key
        when String, Symbol then key.to_s
        when Integer then key
        when Numeric then key.to_f.finite? ? key : nil
        end
      end

      def read_align(align)
        return if align.nil?
        return align.to_sym if (align.is_a?(Symbol) || align.is_a?(String)) && ALIGNS.include?(align.to_sym)

        refuse("align: #{align.inspect[0, 20]} is not :start, :center or :end")
      end

      def read_width(width)
        case width
        when nil, Width then width
        when Hash
          given = width.transform_keys(&:to_sym)
          return pixel(given[:pixel]) if given.key?(:pixel)
          return proportional(given[:proportional], min_width: given[:min_width]) if given.key?(:proportional)

          refuse("width: #{width.inspect[0, 40]} names neither proportional: nor pixel:")
        else
          refuse("width: #{width.inspect[0, 40]} is not table.proportional(n) or table.pixel(n)")
        end
      end

      def positive?(value) = value.is_a?(Numeric) && value.real? && value.to_f.finite? && value.positive?

      def length?(value) = value.is_a?(Numeric) && value.real? && value.to_f.finite? && !value.negative?

      # The original's widths in one pass: each column's width and floor,
      # and the table's floor (the pixel columns plus the smallest room in
      # which every flexible column meets its floor).
      def column_widths
        @column_widths ||= begin
          total = 0.0
          pixels = 0.0
          floors = []
          shown_columns.each do |column|
            if column.width&.type == :pixel
              pixels += column.width.value
            else
              share = column.width ? column.width.value.to_f : 1.0
              total += share
              floors << [ share, floor_of(column.width) ]
            end
          end
          room = total.positive? ? floors.map { |share, floor| floor * total / share }.max.to_f : 0.0
          # Each shown column's width, floor and the width it takes at the
          # table's floor (the original's resolveColumnFloorWidths); nil for
          # a hidden one.
          cells = resolved_columns.map do |column|
            next if column_hidden?(column)

            width = column.width
            if width&.type == :pixel
              [ "#{number(width.value)}px", "#{number(width.value)}px", width.value.to_f ]
            else
              share = width ? width.value.to_f : 1.0
              [ ("#{number(share / total * 100)}%" if total.positive?), "#{number(floor_of(width))}px", room * share / total ]
            end
          end
          { cells: cells, table: pixels + room }
        end
      end

      # The pinned columns' offsets from their edge: the widths, at the
      # table's floor, of the shown columns between them and the edge.
      def pinned_offsets
        cells = column_widths[:cells]
        offsets = {}
        %w[start end].each do |edge|
          indexes = resolved_columns.each_index.select { |index| pinned_edge(resolved_columns[index]) == edge }
          indexes = indexes.reverse if edge == "end"
          travelled = 0.0
          indexes.each do |index|
            next if cells[index].nil?

            offsets[index] = [ edge, travelled ]
            travelled += cells[index][2]
          end
        end
        offsets
      end

      def floor_of(width) = width.nil? ? DEFAULT_FLEXIBLE_COLUMN_MIN_WIDTH : (width.min_width || DEFAULT_MIN_COLUMN_WIDTH)

      def number(value)
        rounded = value.to_f.round(4)
        rounded == rounded.to_i ? rounded.to_i.to_s : rounded.to_s
      end

      # The widths as CSS rules for this table's scope, or nil when it has no
      # columns. Every value is a number this component formatted.
      def widths_sheet
        return @widths_sheet if defined?(@widths_sheet)

        @widths_sheet = if resolved_columns.empty?
                          nil
        else
                          widths = column_widths
                          rules = []
                          rules << "TABLE { min-width: #{number(widths[:table])}px; }" if widths[:table].positive?
                          widths[:cells].each_with_index do |(width, floor), index|
                            next if floor.nil?

                            declarations = [ ("width: #{width};" if width), "min-width: #{floor};" ].compact.join(" ")
                            rules << "TABLE > thead > tr > th:nth-child(#{index + 1}) { #{declarations} }"
                          end
                          pinned_offsets.each do |index, (edge, offset)|
                            rules << "TABLE > :is(thead, tbody, tfoot) > tr > [data-pinned]:nth-child(#{index + 1}) " \
                                     "{ inset-inline-#{edge}: #{number(offset)}px; }"
                          end
                          rules.join("\n")
        end
      end

      def widths_scope = @widths_scope ||= Digest::SHA256.hexdigest(widths_sheet.to_s)[0, 12]

      def widths_style
        return unless widths_sheet

        scope = "[data-astryx-component-table-widths=\"#{widths_scope}\"] > [data-slot=\"table-container\"] > table"
        element_tag(:style, widths_sheet.gsub("TABLE", scope).html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- numbers and fixed words alone
      end

      # The original's generateColumns: the first row's keys, each a
      # proportional column (a share of 1, 2 or 3 by the longest of the first
      # five values) with a floor that fits its heading and longest word.
      def generate_columns
        keys = keys_of(rows_list.first)
        sample = rows_list.first(5)
        keys.map do |key|
          heading = key.empty? ? key : key[0].upcase + key[1..]
          longest = heading.length
          word = heading.length
          sample.each do |row|
            value = value_of(row, key)
            longest = [ longest, measured(value) ].max
            word = [ word, longest_word(value) ].max
          end
          share = if longest <= 6 then 1 elsif longest <= 15 then 2 else 3 end
          floor = [ [ heading.length, word ].max * PX_PER_CHAR, DEFAULT_FLEXIBLE_COLUMN_MIN_WIDTH ].max
          build_column(key: key, header: heading, width: Width.new(type: :proportional, value: share, min_width: floor),
                       align: nil, options: {}.freeze, renderer: nil)
        end
      end

      def keys_of(row)
        if row.is_a?(Hash) then row.keys.map(&:to_s)
        elsif row.respond_to?(:attributes) && row.attributes.respond_to?(:keys) then row.attributes.keys.map(&:to_s)
        else []
        end
      end

      def measured(value)
        case value
        when String, Symbol, Numeric, true, false then value.to_s.length
        else 0
        end
      end

      def longest_word(value) = measured(value).zero? ? 0 : value.to_s.split(/[ \t\n]/).map(&:length).max.to_i

      # Raises in development and test; logs elsewhere and leaves the value
      # unset.
      def refuse(message)
        message = "astryx_component_table #{message}"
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
    end
  end
end
