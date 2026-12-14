# frozen_string_literal: true

module Community
  module ReuiDataGrid
    # A data grid: a table of a host's rows with a pagination row under
    # it, in the original's layouts (dense, cell borders, light, striped,
    # auto widths, a sticky header, resizable columns), whose column
    # headers sort by link or open a menu (sort, pin, move), whose rows
    # select with checkboxes and open as a tree, and whose loading and
    # empty states draw in the table.
    #
    # The block yields the grid. Columns are declared first with
    # grid.column(id, ...) { |row| cell }, then the parts are written where
    # they go: grid.container, grid.scroll_area, grid.table (its block is
    # the table's foot rows, grid.foot_row and grid.foot_cell),
    # grid.toolbar and grid.pagination. Inside a header or a cell,
    # grid.column_header, grid.select_all, grid.row_select and
    # grid.row_expand draw the original's header and row controls.
    #
    # Sorting, paging and the page size are the host's, from the URL: rows:
    # is the page of rows the host's own scope returned, state: a
    # Poetry::Ui::DataTable::State (its sort, direction and page), per_page:
    # the page size and total: the count of every row, and path: builds
    # each link (->(params) { users_path(**params) }). The original sorts
    # and pages in the browser over rows it holds; here every header,
    # menu item and page button is a link to the next state. Column order,
    # pinning, widths, selection and which tree rows are open change in
    # the browser, as the original's do, and the controller dispatches an
    # event for each.
    #
    # Adapted from ReUI's data grid (MIT, Copyright (c) 2025 Keenthemes
    # Inc), https://github.com/keenthemes/reui: DataGrid, DataGridContainer,
    # DataGridScrollArea, DataGridTable, DataGridColumnHeader,
    # DataGridPagination, DataGridTableRowSelect, DataGridTableRowSelectAll,
    # DataGridTableRowExpand, DataGridTableFootRow and the i18n labels. The
    # TanStack table becomes the columns the block declares and the rows
    # the host hands in.
    #
    # @example A sortable page of users
    #   <%= reui_data_grid(rows: @users, total: @count, state: @state, per_page: 5,
    #                      path: ->(params) { users_path(**params) }, class: "space-y-2.5") do |grid| %>
    #     <% grid.column(:name, title: "Name", size: 200, sortable: true, header: :column_header) { |user| user.name } %>
    #     <% grid.column(:email, title: "Email", size: 220) { |user| mail_to(user.email) } %>
    #     <%= grid.container { grid.scroll_area { grid.table } } %>
    #     <%= grid.pagination %>
    #   <% end %>
    # @example Selectable rows with cell borders
    #   <%= reui_data_grid(rows: @orders, per_page: 10, path: ->(params) { orders_path(**params) },
    #                      cell_border: true) do |grid| %>
    #     <% grid.column(:select, header: :select_all, size: 44) { grid.row_select } %>
    #     <% grid.column(:reference, title: "Order", size: 120) { |order| order.reference } %>
    #     <%= grid.container { grid.scroll_area { grid.table } } %>
    #   <% end %>
    # @example Tree rows, two open at load
    #   <%= reui_data_grid(rows: @departments, children_key: :children, expanded: %w[eng eng-platform],
    #                      per_page: 4, path: ->(params) { teams_path(**params) }) do |grid| %>
    #     <% grid.column(:name, title: "Name", size: 260) do |team| %>
    #       <span class="flex items-center gap-1"><%= grid.row_expand %><%= team[:name] %></span>
    #     <% end %>
    #     <%= grid.container { grid.scroll_area { grid.table } } %>
    #     <%= grid.pagination(sizes: [ 4, 8, 16 ]) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :reui_data_grid

      IDENTIFIER = :"community--reui-data-grid"
      WIDTHS = %i[fixed auto].freeze
      LOADING_MODES = %i[skeleton spinner].freeze
      PINS = %i[start end].freeze
      SIZES = [ 5, 10, 25, 50, 100 ].freeze

      # Every built-in string, overridable through labels: or the host's
      # translations at community.reui_data_grid.<key>. %{name} is filled
      # in, so word order belongs to the label.
      LABELS = {
        sort_ascending: "Asc",
        sort_descending: "Desc",
        pin_column_start: "Pin to left",
        pin_column_end: "Pin to right",
        move_column_start: "Move to left",
        move_column_end: "Move to right",
        unpin_column: "Unpin %{title} column",
        resize_column: "Resize %{title} column",
        select_row: "Select row",
        select_all: "Select all",
        expand_row: "Expand row",
        collapse_row: "Collapse row",
        loading: "Loading...",
        empty: "No data available",
        region: "Data grid",
        rows_per_page: "Rows per page",
        pagination_info: "%{from} - %{to} of %{count}",
        previous_page: "Go to previous page",
        next_page: "Go to next page",
        go_to_page: "Go to page %{page}",
        pagination_ellipsis: "..."
      }.freeze

      AGENT_RULES = [
        "Declare every column with grid.column(id, title:, size:) { |row| cell } BEFORE writing grid.table; the " \
        "cell block returns or writes the cell's markup.",
        "Sorting and paging are links: pass state: Poetry::Ui::DataTable::State.from_params(params, sortable: [...]), " \
        "per_page:, total: and path: ->(params) { url }, and hand in only the current page of rows.",
        "header: :column_header draws the sort button or the column menu; header: :select_all with " \
        "{ grid.row_select } as the cell makes a selection column; grid.row_expand goes in a tree column's cell.",
        "Listen for community--reui-data-grid:selection-change, :expanded-change, :column-order-change, " \
        ":column-pin-change and :column-resize to keep what a person changed."
      ].freeze

      requires_content "the columns (grid.column) and the parts: grid.container, grid.scroll_area, grid.table " \
                       "and grid.pagination"

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            action :command, on: :command
            action :selectionChanged, on: "poetry:checkbox-group:change"
          end
          controller :checkbox_group do
            register
            action :changed, on: "poetry:checkbox:change"
          end
        end
        on(:select_all) { controller(:checkbox_group) { target :all } }
        on(:row_select) { controller(:checkbox_group) { target :item } }
        on(:row_expand_button) { controller(IDENTIFIER) { action :toggleRow, on: :click } }
        on :resize_handle do
          controller IDENTIFIER do
            action :resizeStart, on: :pointerdown
            action :resizeKey, on: :keydown
            action :resizeReset, on: :dblclick
          end
        end
        on(:unpin_button) { controller(IDENTIFIER) { action :unpin, on: :click } }
        on(:page_size) { controller(IDENTIFIER) { action :pageSize, on: "poetry:select:change" } }
      end

      option :rows, ActiveModel::Type::Value.new, default: [],
                                                  doc: "The rows of the current page: hashes (symbol or string keys) " \
                                                       "or objects, in the order the host's scope returned them."
      option :total, :integer, doc: "How many rows there are in all, for the range and the page count (the rows' " \
                                    "count when unset)."
      option :state, ActiveModel::Type::Value.new,
             doc: "A Poetry::Ui::DataTable::State: the sorted column, its direction and the page. A sortable column " \
                  "must be in its sortable: list."
      option :per_page, :integer, default: 10, doc: "The page size, shown in the rows-per-page select."
      option :path, ActiveModel::Type::Value.new,
             doc: "->(params) { url } for every sort, page and page-size link; params carry sort, dir, page, q and " \
                  "per_page."
      option :id_key, ActiveModel::Type::Value.new, default: :id,
                                                    doc: "The key (or method) of each row's id, written as data-row-id."
      option :children_key, ActiveModel::Type::Value.new,
             doc: "Tree rows: the key (or method) holding a row's child rows. Pages count the top rows only."
      option :expanded, ActiveModel::Type::Value.new, default: [],
                                                      doc: "The ids of the rows open at load, or true for every row."
      option :row_detail, ActiveModel::Type::Value.new,
             doc: "->(row) { markup }: a full-width panel under each row, opened by grid.row_expand."
      option :column_order, ActiveModel::Type::Value.new,
             doc: "Column ids in the order to draw them; columns it leaves out follow in declaration order."
      option :label, :string, doc: "The scroll region's accessible name (\"Data grid\" by default)."
      option :labels, ActiveModel::Type::Value.new, default: {},
                                                    doc: "Overrides for the built-in strings, by LABELS key."
      option :loading, :boolean, default: false, doc: "Draws the loading state in place of the rows."
      option :loading_mode, :symbol, default: :skeleton,
                                     doc: "skeleton (a page of rows of each column's skeleton:) or spinner."
      option :loading_message, :string, doc: "The spinner's words (the loading label by default)."
      option :empty_message, :string, doc: "The words of an empty table (the empty label by default)."
      option :dense, :boolean, default: false, doc: "Tighter cells: 32px headers, 6px by 8px cell padding."
      option :cell_border, :boolean, default: false, doc: "A rule between columns as well as rows."
      option :row_border, :boolean, default: true, doc: "A rule under each row (false for the light table)."
      option :row_rounded, :boolean, default: false, doc: "Rounds each row's ends, for stripes and the hover wash."
      option :striped, :boolean, default: false, doc: "Every odd row in the muted colour, with no rules."
      option :header_background, :boolean, default: false, doc: "The header row in the muted colour."
      option :header_border, :boolean, default: true, doc: "A rule under the header row."
      option :header_sticky, :boolean, default: false,
                                       doc: "Keeps the header in view while a scroll area with a height scrolls."
      option :footer_background, :boolean, default: false, doc: "The foot rows in the muted colour."
      option :width, :symbol, default: :fixed,
                              doc: "fixed spreads the columns' size: over the width; auto sizes them by content."
      option :columns_resizable, :boolean, default: false,
                                           doc: "Columns keep their size: in pixels, a handle on each header resizes " \
                                                "one, and a filler takes the room left."
      option :columns_movable, :boolean, default: false,
                                         doc: "The column menu moves a column left or right."
      option :columns_pinnable, :boolean, default: false,
                                          doc: "The column menu pins a column to either edge, where it stays while " \
                                               "the rest scrolls."
      option :row_attributes, ActiveModel::Type::Value.new,
             doc: "->(row, index) { { data: {...} } }: attributes merged onto each body <tr>."
      option :render_row, ActiveModel::Type::Value.new,
             doc: "->(row, index, html) { html }: receives each body row's markup and returns what is drawn."

      validates :width, inclusion: { in: WIDTHS }
      validates :loading_mode, inclusion: { in: LOADING_MODES }

      part "reui-data-grid", "The grid: the parts the block writes, the controller's root"
      part "reui-data-grid-container", "grid.container: the clipping box around the scroll area"
      part "reui-data-grid-scroll-area", "grid.scroll_area: Poetry's ScrollArea, a named region that scrolls"
      part "reui-data-grid-toolbar", "grid.toolbar: a row for controls above the table"
      part "reui-data-grid-table-viewport", "The box the table draws in"
      part "reui-data-grid-table", "The <table>",
           states: { "data-width" => { condition: "always", values: WIDTHS.map(&:to_s) },
                     "data-resizable" => "columns_resizable:", "data-pinnable" => "columns_pinnable:" }
      part "reui-data-grid-header", "The <thead>"
      part "reui-data-grid-head-row", "The header row"
      part "reui-data-grid-head", "A header cell",
           states: { "data-column-id" => "its column's id", "data-column-index" => "its place, from 0",
                     "data-pinned" => { condition: "when pinned", values: %w[start end] },
                     "data-last-col" => { condition: "on the pinned edge", values: %w[start end] } }
      part "reui-data-grid-fill-head", "The filler header cell of a resizable grid"
      part "reui-data-grid-spacer", "The gap under the header of a striped or rule-less grid"
      part "reui-data-grid-body", "The <tbody>"
      part "reui-data-grid-row", "A body row",
           states: { "data-row-id" => "the row's id", "data-row-index" => "its place in the body, from 0",
                     "data-depth" => "a tree row's depth, from 1", "data-parent-row-id" => "its parent row's id" }
      part "reui-data-grid-cell", "A body cell",
           states: { "data-column-id" => "its column's id", "data-column-index" => "its column's place, from 0",
                     "data-row-index" => "its row's place, from 0",
                     "data-pinned" => { condition: "when pinned", values: %w[start end] } }
      part "reui-data-grid-fill-cell", "The filler cell of a resizable grid's row"
      part "reui-data-grid-detail-row", "row_detail:'s panel row under a row, shown while the row is open"
      part "reui-data-grid-skeleton-row", "A loading row"
      part "reui-data-grid-empty", "The words of an empty table"
      part "reui-data-grid-spinner", "The spinner of a loading table"
      part "reui-data-grid-foot", "The <tfoot> holding the table block's foot rows"
      part "reui-data-grid-foot-row", "grid.foot_row"
      part "reui-data-grid-foot-cell", "grid.foot_cell"
      part "reui-data-grid-column-header", "grid.column_header: the label, the sort link or the menu"
      part "reui-data-grid-column-label", "A column header's plain label"
      part "reui-data-grid-unpin", "The unpin button's holder, shown while the column is pinned"
      part "reui-data-grid-unpin-button", "The unpin button"
      part "reui-data-grid-resize-handle", "A header's resize handle (role=separator)",
           states: { "data-resizing" => "while it drags" }
      part "reui-data-grid-select-all", "grid.select_all: Poetry's Checkbox over every row"
      part "reui-data-grid-row-select", "grid.row_select: Poetry's Checkbox for one row"
      part "reui-data-grid-row-expand", "grid.row_expand: the indent and the toggle of a tree row",
           states: { "data-depth" => "the row's depth" }
      part "reui-data-grid-row-expand-button", "The toggle, aria-expanded while the row is open"
      part "reui-data-grid-pagination", "grid.pagination: rows per page, the range and the pages"
      part "reui-data-grid-page-size", "The rows-per-page label and select",
           states: { "data-urls" => "each page size's link, as JSON" }
      part "reui-data-grid-page-nav", "The range and the page buttons"
      part "reui-data-grid-page-info", "The \"1 - 5 of 10\" range"
      part "reui-data-grid-pages", "The previous, page and next buttons"

      # One column, as grid.column declared it.
      Column = Data.define(:id, :title, :header, :size, :sortable, :pinned, :pinnable, :hidden, :resizable,
                           :header_class, :cell_class, :skeleton, :cell) do
        # The key the column sorts by, or nil.
        def sort_key = sortable ? (sortable == true ? id : sortable.to_s) : nil
      end

      # One body row: the host's row, its id and place, and its tree facts.
      Entry = Data.define(:row, :id, :index, :depth, :parent_id, :expandable, :expanded, :shown)

      # Raises without a block.
      # @api private
      def before_render
        ensure_content!
      end

      # The grid: the block's parts in a div.
      # @api private
      def call
        element_tag(:div, content.to_s, **root_attributes)
      end

      # The root: its id, which the table's ids and an add-on's commands name.
      def root_attributes
        super("id" => grid_id)
      end

      # Declares one column. Its block draws each cell from the row (the
      # row's value at id when there is none).
      #
      # @param id [Symbol, String] the column's id, written as data-column-id
      # @param title [String] the header's words (the id, humanized, when unset)
      # @param header [nil, Symbol, Proc] nil draws the title; :column_header the
      #   sort button or menu; :select_all the select-all box; a proc, called with
      #   the column, draws anything
      # @param size [Integer] the width in pixels (a share of the width when not resizable)
      # @param sortable [Boolean, String] sorts by the id (true) or by the key given
      # @param pinned [Symbol] :start or :end pins it at load
      # @param pinnable [Boolean] false keeps it out of the pin items
      # @param hidden [Boolean] drawn hidden, for a host or add-on to show
      # @param resizable [Boolean] false gives it no resize handle
      # @param header_class [String] classes for its header cell
      # @param cell_class [String] classes for its body cells
      # @param skeleton [String] markup for its cells while loading
      # @return [nil]
      def column(id, title: nil, header: nil, size: 150, sortable: false, pinned: nil, pinnable: true, hidden: false,
                 resizable: true, header_class: nil, cell_class: nil, skeleton: nil, &cell)
        id = id.to_s
        raise ArgumentError, "reui_data_grid: a column #{id.inspect} is declared twice" if column_defs.any? { _1.id == id }
        raise ArgumentError, "reui_data_grid: pinned: takes :start or :end" if pinned && !PINS.include?(pinned.to_sym)

        definition = Column.new(id: id, title: title || id.humanize, header: header, size: Integer(size),
                                sortable: sortable, pinned: pinned&.to_sym, pinnable: pinnable, hidden: hidden,
                                resizable: resizable, header_class: header_class, cell_class: cell_class,
                                skeleton: skeleton, cell: cell)
        check_sortable!(definition)
        column_defs << definition
        @ordered_columns = nil
        @sorted_columns = nil
        nil
      end

      # The box the scroll area sits in, clipping the table's corners.
      #
      # @return [ActiveSupport::SafeBuffer]
      def container(**attributes, &block)
        part_tag(:div, :container, {}, attributes, &block)
      end

      # Poetry's ScrollArea round the table: a named region that scrolls
      # both ways.
      #
      # @param label [String] the region's name (the grid's label: or "Data grid")
      # @return [ActiveSupport::SafeBuffer]
      def scroll_area(label: nil, **attributes, &block)
        own = part_attributes(:scroll_area, {}, attributes)
        render(Poetry::Ui::ScrollArea::Component.new(label: label || region_label, **own)) do
          block ? helpers.capture(&block) : ""
        end
      end

      # A row above the table for controls: search, filters, a column menu.
      #
      # @return [ActiveSupport::SafeBuffer]
      def toolbar(**attributes, &block)
        part_tag(:div, :toolbar, {}, attributes, &block)
      end

      # The table. Its block, when given, is the foot: grid.foot_row with
      # grid.foot_cell inside.
      #
      # @return [ActiveSupport::SafeBuffer]
      def table(**attributes, &block)
        raise ArgumentError, "reui_data_grid: declare the columns with grid.column before grid.table" if column_defs.empty?

        foot = block ? helpers.capture(&block) : nil
        own = { "data-width" => width.to_s }
        own["data-resizable"] = "" if columns_resizable
        own["data-pinnable"] = "" if columns_pinnable
        own["aria-busy"] = "true" if loading
        table_class = classnames(css(:table), css(width == :auto && !columns_resizable ? :table_auto : :table_fixed))
        parts = [ colgroup, table_head ]
        parts << element_tag(:tbody, "", **element_attributes(:spacer, { "aria-hidden" => "true" })) if striped || !row_border
        parts << element_tag(:tbody, body_markup, **element_attributes(:body, { "class" => body_class }))
        parts << element_tag(:tfoot, foot, **element_attributes(:foot, { "class" => foot_class })) if foot.present?
        table = element_tag(:table, safe_join(parts),
                            **part_attributes(:table, own, attributes, base: table_class))
        element_tag(:div, table, **element_attributes(:table_viewport))
      end

      # One foot row; its cells are grid.foot_cell.
      #
      # @return [ActiveSupport::SafeBuffer]
      def foot_row(**attributes, &block)
        base = classnames(css(:foot_row), (css(:foot_row_background) if footer_background),
                          (css(:foot_row_border) if row_border), (css(:head_row_cell_border) if cell_border))
        inner = block ? helpers.capture(&block) : ""
        inner = safe_join([ inner, fill_cell(:foot) ]) if columns_resizable
        element_tag(:tr, inner, **part_attributes(:foot_row, {}, attributes, base: base))
      end

      # One foot cell.
      #
      # @param colspan [Integer] the columns it spans
      # @return [ActiveSupport::SafeBuffer]
      def foot_cell(colspan: nil, **attributes, &block)
        base = classnames(css(:foot_cell), cell_spacing, (css(:foot_row_background) if footer_background),
                          (css(:cell_border) if cell_border))
        own = colspan ? { "colspan" => colspan.to_s } : {}
        part_tag(:td, :foot_cell, own, attributes, base: base, &block)
      end

      # The original's column header: the title alone; a sort link (it cycles
      # ascending, descending and back) on a sortable column; or, when the
      # column can be pinned or moved, or filter: or a block adds to it, a
      # menu of those actions behind the title.
      #
      # @param column [Column, String, Symbol] the column (a header proc is called with it) or its id
      # @param icon [String] markup before the title
      # @param filter [String] markup for a row at the top of the menu
      # @yield [menu] the Poetry DropdownMenu, after its own items, for more items
      # @return [ActiveSupport::SafeBuffer]
      def column_header(column, icon: nil, filter: nil, **attributes, &block)
        column = column_named(column)
        words = safe_join([ icon, column.title, sort_icon(column) ].compact)
        inner = if menu?(column, filter, block)
                  safe_join([ column_menu(column, words, filter, &block), unpin(column) ].compact)
        elsif column.sortable
                  render(Poetry::Ui::Button::Component.new(href: sort_cycle_url(column), variant: :ghost,
                                                           class: css(:column_button), disabled: loading)) { words }
        end
        return part_tag(:div, :column_label, {}, attributes) { words } unless inner

        base = menu?(column, filter, block) ? css(:column_header_menu) : css(:column_header)
        element_tag(:div, inner, **part_attributes(:column_header, {}, attributes, base: base))
      end

      # The select-all box: Poetry's Checkbox, checked, mixed or clear by the
      # rows' boxes.
      #
      # @return [ActiveSupport::SafeBuffer]
      def select_all(**attributes)
        own = part_attributes(:select_all, {}, attributes)
        render(Poetry::Ui::Checkbox::Component.new(label: say(:select_all), disabled: loading || rows.empty?, **own))
      end

      # One row's box, inside a cell block: Poetry's Checkbox, its value the
      # row's id.
      #
      # @param checked [Boolean] checked at load
      # @return [ActiveSupport::SafeBuffer]
      def row_select(checked: false, **attributes)
        entry = entry_for!(:row_select)
        own = part_attributes(:row_select, { "data-row-id" => entry.id }, attributes)
        render(Poetry::Ui::Checkbox::Component.new(label: say(:select_row), checked: checked, **own))
      end

      # A tree row's indent and toggle, inside a cell block: a chevron button
      # on a row with children (or a detail panel), a narrow spacer on a leaf.
      #
      # @return [ActiveSupport::SafeBuffer]
      def row_expand(**attributes)
        entry = entry_for!(:row_expand)
        inner = if entry.expandable
                  button_class = classnames(css(:row_expand_button), (css(:row_expand_button_dense) if dense))
                  own = { "type" => "button", "aria-expanded" => entry.expanded.to_s,
                          "aria-label" => say(entry.expanded ? :collapse_row : :expand_row),
                          "data-expand-label" => say(:expand_row), "data-collapse-label" => say(:collapse_row),
                          "class" => button_class }
                  element_tag(:button, icon(:"chevron-down", :row_expand_icon),
                              **element_attributes(:row_expand_button, own))
        else
                  element_tag(:span, "", "aria-hidden" => "true", "class" => css(:row_expand_leaf))
        end
        part_tag(:span, :row_expand, { "data-depth" => entry.depth.to_s }, attributes) { inner }
      end

      # The pagination row: the rows-per-page select, the "1 - 5 of 10" range
      # and the page buttons, each a link.
      #
      # @param sizes [Array<Integer>] the page sizes offered
      # @param more_limit [Integer] how many page buttons the middle shows
      # @param info [String] the range's template, with {from}, {to} and {count}
      # @return [ActiveSupport::SafeBuffer]
      def pagination(sizes: SIZES, more_limit: 5, info: nil, **attributes)
        left = loading ? skeleton(:page_size_skeleton) : page_size_select(sizes)
        right = loading ? skeleton(:page_info_skeleton) : page_nav(info, more_limit)
        own_left = element_attributes(:page_size, { "data-urls" => page_size_urls(sizes).to_json })
        part_tag(:div, :pagination, {}, attributes) do
          safe_join([ element_tag(:div, left, **own_left), right ])
        end
      end

      # A row's id, as data-row-id carries it.
      #
      # @return [String]
      def row_id(row)
        value_of(row, id_key).to_s
      end

      private

      def grid_id = @grid_id ||= poetry_instance_id("reui-data-grid")

      def column_defs = @column_defs ||= []

      # The columns in drawing order: column_order: first, then pinned to the
      # start, the rest, and pinned to the end.
      def ordered_columns
        @ordered_columns ||= begin
          starts = sorted_columns.select { _1.pinned == :start }
          ends = sorted_columns.select { _1.pinned == :end }
          starts + (sorted_columns - starts - ends) + ends
        end
      end

      # The columns in column_order:, the rest after in declaration order;
      # pins aside (data-column-order).
      def sorted_columns
        @sorted_columns ||= begin
          order = Array(column_order).map(&:to_s)
          column_defs.each_with_index.sort_by { |definition, index| [ order.index(definition.id) || (order.size + index), index ] }.map(&:first)
        end
      end

      def column_named(column)
        return column if column.is_a?(Column)

        column_defs.find { _1.id == column.to_s } || raise(ArgumentError, "reui_data_grid: no column #{column.inspect}")
      end

      def check_sortable!(definition)
        key = definition.sort_key
        return unless key

        raise ArgumentError, "reui_data_grid: a sortable column needs path:" unless path
        return if state.nil? || state.sortable?(key)

        raise ArgumentError, "reui_data_grid: column #{key.inspect} is sortable here but not in the state's " \
                             "sortable: list (#{state.sortable.inspect})"
      end

      def grid_state = state || Poetry::Ui::DataTable::State.new

      def page = grid_state.page

      def record_count = total || rows.size

      def page_count = per_page.to_i.positive? ? (record_count.to_f / per_page).ceil : 1

      # A link to the state the params describe, the page size riding along.
      def url_for(params)
        path.call(params.merge(per_page: per_page))
      end

      # --- labels ---

      def say(key, **values)
        given = (labels || {}).to_h.transform_keys(&:to_sym)[key]
        template = given || t("community.reui_data_grid.#{key}", default: LABELS.fetch(key))
        template.to_s.gsub(/%\{(\w+)\}/) { values.fetch(::Regexp.last_match(1).to_sym, "").to_s }
      end

      def region_label = label.presence || say(:region)

      # --- the rows ---

      def value_of(row, key)
        return row[key.to_sym] if row.is_a?(Hash) && row.key?(key.to_sym)
        return row[key.to_s] if row.is_a?(Hash)

        row.public_send(key)
      end

      def expanded_ids
        @expanded_ids ||= expanded == true ? nil : Array(expanded).map(&:to_s)
      end

      def open?(id) = expanded_ids.nil? || expanded_ids.include?(id)

      def tree? = children_key.present? || row_detail.present?

      # The body rows in order, a tree flattened depth first; a row under a
      # closed one is drawn hidden.
      def entries
        @entries ||= begin
          list = []
          walk = lambda do |items, depth, parent, shown|
            items.each do |row|
              id = row_id(row)
              children = children_key ? Array(value_of(row, children_key)) : []
              expandable = children.any? || row_detail.present?
              expanded = expandable && open?(id)
              list << Entry.new(row: row, id: id, index: list.size, depth: depth, parent_id: parent,
                                expandable: expandable, expanded: expanded, shown: shown)
              walk.call(children, depth + 1, id, shown && expanded) if children.any?
            end
          end
          walk.call(Array(rows), 0, nil, true)
          list
        end
      end

      def entry_for!(part)
        @current_entry || raise(ArgumentError, "reui_data_grid: grid.#{part} goes inside a cell block")
      end

      # --- the table ---

      def resizable?(column) = columns_resizable && column.resizable

      # Where the filler column goes: after the last column not pinned to the end.
      def fill_at
        ordered_columns.rindex { _1.pinned != :end }.to_i + 1
      end

      def colgroup
        cols = ordered_columns.map do |column|
          own = { "data-column-id" => column.id }
          own["width"] = column.size.to_s unless width == :auto && !columns_resizable
          own["hidden"] = true if column.hidden
          tag.col(**own)
        end
        cols.insert(fill_at, tag.col("data-fill" => "")) if columns_resizable
        element_tag(:colgroup, safe_join(cols))
      end

      def table_head
        head_class = classnames(css(:header), (css(:header_sticky) if header_sticky))
        row_class = classnames(css(:head_row), (css(:head_row_border) if header_border),
                               (css(:head_row_cell_border) if cell_border),
                               (css(:head_row_plain) if striped || !header_background))
        cells = ordered_columns.each_with_index.map { |column, index| head_cell(column, index) }
        if columns_resizable
          fill_class = classnames(css(:fill_head), (css(:fill_head_background) if header_background))
          cells.insert(fill_at, element_tag(:th, "", **element_attributes(:fill_head, { "aria-hidden" => "true",
                                                                                       "class" => fill_class })))
        end
        element_tag(:thead, element_tag(:tr, safe_join(cells), **element_attributes(:head_row, { "class" => row_class })),
                    **element_attributes(:header, { "class" => head_class, "data-sticky" => (header_sticky ? "" : nil) }))
      end

      def head_cell(column, index)
        own = { "scope" => "col", "data-column-id" => column.id, "data-column-index" => index.to_s,
                "aria-sort" => aria_sort(column), "class" => head_class(column) }
        own["data-pinned"] = column.pinned.to_s if column.pinned
        own["data-last-col"] = pin_edge(column)
        own["hidden"] = true if column.hidden
        own.merge!(edge_marks(column))
        own["data-column-order"] = sorted_columns.index(column).to_s
        inner = [ head_content(column) ]
        inner << resize_handle(column) if resizable?(column)
        element_tag(:th, safe_join(inner), **element_attributes(:head, own))
      end

      def head_content(column)
        case column.header
        when nil then column.title
        when :column_header then column_header(column)
        when :select_all then select_all
        when Proc then column.header.arity.zero? ? helpers.capture(&column.header) : helpers.capture(column, &column.header)
        else column.header.to_s
        end
      end

      def head_class(column)
        classnames(css(:head), (dense ? css(:head_spacing_dense) : css(:head_spacing)),
                   (css(:head_background) if header_background), (css(:cell_border) if cell_border),
                   (css(:cell_border_off) if cell_border && columns_resizable),
                   (css(:head_resizable) if resizable?(column)),
                   (css(:head_resizable_last) if resizable?(column) && column.pinned != :end),
                   column.header_class)
      end

      # The marks of the drawn edges, which the controller moves with the
      # columns: data-last on the last column, data-last-center on the last
      # one not pinned to the end (the filler follows it).
      def edge_marks(column)
        shown = ordered_columns.reject(&:hidden)
        marks = {}
        marks["data-last"] = "" if shown.last == column
        marks["data-last-center"] = "" if shown.reject { _1.pinned == :end }.last == column
        marks
      end

      # The pinned edge a cell draws its separator on: the last start-pinned
      # column and the first end-pinned one.
      def pin_edge(column)
        return "start" if column.pinned == :start && ordered_columns.select { _1.pinned == :start }.last == column
        return "end" if column.pinned == :end && ordered_columns.find { _1.pinned == :end } == column

        nil
      end

      def aria_sort(column)
        return nil unless column.sortable

        return "none" unless grid_state.sorted_by?(column.sort_key)

        grid_state.dir == "desc" ? "descending" : "ascending"
      end

      def resize_handle(column)
        place = classnames(css(:resize_handle_place), (css(:resize_handle_quiet) if cell_border))
        own = { "role" => "separator", "aria-orientation" => "vertical", "tabindex" => "0",
                "aria-label" => say(:resize_column, title: column.title), "aria-valuenow" => column.size.to_s,
                "aria-valuemin" => "40", "data-column-id" => column.id, "data-default-size" => column.size.to_s,
                "class" => classnames(css(:resize_handle), place) }
        element_tag(:span, "", **element_attributes(:resize_handle, own))
      end

      def body_class = classnames(css(:body), (css(:body_rounded) if row_rounded))

      def foot_class = classnames(css(:foot), (css(:foot_border) if row_border))

      def row_class
        @row_class ||= classnames(css(:row), (css(:row_border) if row_border && !striped && !cell_border),
                                  (css(:row_border_tree) if tree?), (css(:row_cell_border) if cell_border),
                                  (css(:row_striped) if striped))
      end

      def cell_spacing = dense ? css(:cell_spacing_dense) : css(:cell_spacing)

      def cell_class(column)
        classnames(css(:cell), cell_spacing, (css(:cell_border) if cell_border),
                   (css(:cell_border_off) if cell_border && columns_resizable),
                   (css(:cell_truncate) if resizable?(column)), column.cell_class)
      end

      def colspan = ordered_columns.size + (columns_resizable ? 1 : 0)

      def body_markup
        return skeleton_rows if loading && loading_mode == :skeleton
        return spinner_row if loading
        return empty_row if entries.empty?

        safe_join(entries.map { |entry| body_row(entry) })
      end

      def body_row(entry)
        own = { "data-row-id" => entry.id, "data-row-index" => entry.index.to_s, "class" => row_class }
        own["data-depth"] = entry.depth.to_s if entry.depth.positive?
        own["data-parent-row-id"] = entry.parent_id if entry.parent_id
        own["hidden"] = true unless entry.shown
        extra = row_attributes ? row_attributes.call(entry.row, entry.index).to_h : {}
        @current_entry = entry
        cells = ordered_columns.each_with_index.map { |column, index| body_cell(column, index, entry) }
        cells.insert(fill_at, fill_cell(:body)) if columns_resizable
        html = element_tag(:tr, safe_join(cells), **Poetry::Core::HTML::Attributes.merged(element_attributes(:row, own), extra))
        html = safe_join([ html, detail_row(entry) ]) if row_detail
        render_row ? render_row.call(entry.row, entry.index, html) : html
      ensure
        @current_entry = nil
      end

      def body_cell(column, index, entry)
        own = { "data-column-id" => column.id, "data-column-index" => index.to_s,
                "data-row-index" => entry.index.to_s, "class" => cell_class(column) }
        own["data-pinned"] = column.pinned.to_s if column.pinned
        own["data-last-col"] = pin_edge(column)
        own["hidden"] = true if column.hidden
        own.merge!(edge_marks(column))
        element_tag(:td, cell_content(column, entry.row), **element_attributes(:cell, own))
      end

      def cell_content(column, row)
        return value_of(row, column.id).to_s unless column.cell

        column.cell.arity.zero? ? helpers.capture(&column.cell) : helpers.capture(row, &column.cell)
      end

      def detail_row(entry)
        own = { "data-parent-row-id" => entry.id, "class" => (css(:row_border) if row_border) }
        own["hidden"] = true unless entry.shown && entry.expanded
        cell = element_tag(:td, helpers.capture(entry.row, &row_detail), "colspan" => colspan.to_s)
        element_tag(:tr, cell, **element_attributes(:detail_row, own))
      end

      def fill_cell(section)
        element_tag(:td, "", **element_attributes(:fill_cell, { "aria-hidden" => "true", "data-fill" => section.to_s }))
      end

      def empty_row
        message = element_tag(:div, empty_message.presence || say(:empty), **element_attributes(:empty))
        element_tag(:tr, element_tag(:td, message, "colspan" => colspan.to_s, "class" => css(:empty_cell)))
      end

      def spinner_row
        words = loading_message.presence || say(:loading)
        spinner = render(Poetry::Ui::Spinner::Component.new(label: words, **element_attributes(:spinner)))
        box = element_tag(:div, safe_join([ spinner, words ]), "class" => css(:spinner_box))
        element_tag(:tr, element_tag(:td, box, "colspan" => colspan.to_s, "class" => css(:spinner_cell)))
      end

      def skeleton_rows
        rows = Array.new(per_page.to_i.clamp(1, 100)) do
          cells = ordered_columns.map do |column|
            own = { "data-column-id" => column.id, "class" => cell_class(column) }
            own["hidden"] = true if column.hidden
            own.merge!(edge_marks(column))
            element_tag(:td, column.skeleton || "", **own)
          end
          cells.insert(fill_at, fill_cell(:body)) if columns_resizable
          element_tag(:tr, safe_join(cells), **element_attributes(:skeleton_row, { "class" => row_class }))
        end
        safe_join(rows)
      end

      # --- the column header ---

      def menu?(column, filter, block)
        columns_movable || (columns_pinnable && column.pinnable) || filter.present? || block.present?
      end

      def sort_icon(column)
        return nil unless column.sortable
        return icon(:"chevrons-up-down", :sort_icon_idle) unless grid_state.sorted_by?(column.sort_key)

        icon(grid_state.dir == "desc" ? :"arrow-down" : :"arrow-up", :sort_icon)
      end

      def icon(name, element)
        render(Poetry::Ui::Icon::Component.new(name: name, class: css(element)))
      end

      # The params of a sort: a column and its direction, or none.
      def sort_params(column, dir)
        base = grid_state.to_params.except(:page, :sort, :dir)
        dir ? base.merge(sort: column.sort_key, dir: dir) : base
      end

      # The header link's next state: unsorted to ascending to descending to unsorted.
      def sort_cycle_url(column)
        next_dir = if !grid_state.sorted_by?(column.sort_key) then "asc"
        elsif grid_state.dir == "asc" then "desc"
        end
        url_for(sort_params(column, next_dir))
      end

      def column_menu(column, words, filter, &block)
        menu = Poetry::Ui::DropdownMenu::Component.new(align: :start, content_class: css(:menu_content), disabled: loading)
        render(menu) do |dropdown|
          dropdown.with_trigger(variant: :ghost, class: css(:column_button)) { words }
          sections = []
          sections << -> { dropdown.with_label { filter } } if filter.present?
          sections << -> { sort_items(dropdown, column) } if column.sortable
          sections << -> { pin_items(dropdown, column) } if columns_pinnable && column.pinnable
          sections << -> { move_items(dropdown, column) } if columns_movable
          sections.each_with_index do |section, index|
            dropdown.with_separator if index.positive?
            section.call
          end
          dropdown.with_separator if block && sections.any?
          block&.call(dropdown)
          dropdown.with_label { column.title } if sections.empty? && !block
        end
      end

      def sort_items(dropdown, column)
        sorted = grid_state.sorted_by?(column.sort_key) ? grid_state.dir : nil
        [ [ "asc", :"arrow-up", :sort_ascending ], [ "desc", :"arrow-down", :sort_descending ] ].each do |dir, name, key|
          href = url_for(sort_params(column, sorted == dir ? nil : dir))
          dropdown.with_item(href: href) { menu_row(name, say(key), sorted == dir) }
        end
      end

      def pin_items(dropdown, column)
        [ [ :start, :"arrow-left-to-line", :pin_column_start ], [ :end, :"arrow-right-to-line", :pin_column_end ] ].each do |side, name, key|
          own = { "data-reui-data-grid-action" => "pin-#{side}", "data-reui-data-grid-column" => column.id }
          own["data-pin-active"] = "" if column.pinned == side
          dropdown.with_item(**own) { menu_row(name, say(key), :toggle) }
        end
      end

      def move_items(dropdown, column)
        peers = ordered_columns.select { _1.pinned == column.pinned && !_1.hidden }
        at = peers.index(column)
        [ [ "start", :"arrow-left", :move_column_start, at.to_i.zero? ],
          [ "end", :"arrow-right", :move_column_end, at.nil? || at == peers.size - 1 ] ].each do |side, name, key, edge|
          own = { "data-reui-data-grid-action" => "move-#{side}", "data-reui-data-grid-column" => column.id }
          dropdown.with_item(disabled: edge || column.pinned.present?, **own) { menu_row(name, say(key), nil) }
        end
      end

      # A menu row: its icon, its words, and a check when it is the state
      # (:toggle draws the check for the controller to show).
      def menu_row(name, words, check)
        mark = case check
        when true then icon(:check, :menu_check_on)
        when :toggle then icon(:check, :menu_check)
        end
        safe_join([ icon(name, :menu_icon), element_tag(:span, words, "class" => css(:menu_text)), mark ].compact)
      end

      def unpin(column)
        return nil unless columns_pinnable && column.pinnable

        words = say(:unpin_column, title: column.title)
        button = render(Poetry::Ui::Button::Component.new(
                          size: :"icon-sm", variant: :ghost, label: words, title: words,
                          **element_attributes(:unpin_button, { "class" => css(:unpin_button),
                                                                "data-reui-data-grid-column" => column.id })
                        )) { icon(:"pin-off", :unpin_icon) }
        element_tag(:span, button, **element_attributes(:unpin))
      end

      # --- the pagination ---

      def skeleton(element)
        render(Poetry::Ui::Skeleton::Component.new(class: css(element)))
      end

      def page_size_urls(sizes)
        first_row = (page - 1) * per_page.to_i
        sizes.to_h do |size|
          number = (first_row / size) + 1
          params = grid_state.to_params.except(:page)
          params[:page] = number if number > 1
          [ size.to_s, path ? path.call(params.merge(per_page: size)) : nil ]
        end
      end

      def page_size_select(sizes)
        words = say(:rows_per_page)
        select = Poetry::Ui::Select::Component.new(value: per_page.to_s, size: :sm, align: :start,
                                                   trigger_class: css(:page_size_trigger),
                                                   content_class: css(:page_size_content), "aria-label" => words)
        control = render(select) do |picker|
          sizes.each { |size| picker.with_item(value: size.to_s) { size.to_s } }
        end
        safe_join([ element_tag(:div, words, "class" => css(:page_size_label)), control ])
      end

      def page_nav(info, more_limit)
        from = record_count.zero? ? 0 : ((page - 1) * per_page) + 1
        to = [ page * per_page, record_count ].min
        words = if info
                  info.gsub("{from}", from.to_s).gsub("{to}", to.to_s).gsub("{count}", record_count.to_s)
        else
                  say(:pagination_info, from: from, to: to, count: record_count)
        end
        parts = [ element_tag(:div, words, **element_attributes(:page_info)) ]
        parts << pages(more_limit) if page_count > 1
        element_tag(:div, safe_join(parts), **element_attributes(:page_nav))
      end

      def pages(more_limit)
        buttons = [ arrow(:previous_page, :"chevron-left", page - 1, page <= 1) ]
        pagination_items(page - 1, page_count, more_limit).each do |kind, index|
          buttons << (kind == :page ? page_button(index) : ellipsis_button(index))
        end
        buttons << arrow(:next_page, :"chevron-right", page + 1, page >= page_count)
        element_tag(:div, safe_join(buttons), **element_attributes(:pages))
      end

      def page_url(number)
        url_for(grid_state.page_params(number))
      end

      def arrow(key, name, number, disabled)
        render(Poetry::Ui::Button::Component.new(size: :"icon-sm", variant: :ghost, label: say(key),
                                                 href: (page_url(number) unless disabled), disabled: disabled,
                                                 class: css(:page_arrow))) { icon(name, :page_arrow_icon) }
      end

      def page_button(index)
        current = index == page - 1
        own = { "aria-label" => say(:go_to_page, page: index + 1) }
        own["aria-current"] = "page" if current
        render(Poetry::Ui::Button::Component.new(size: :sm, variant: :ghost, href: page_url(index + 1),
                                                 class: css(current ? :page_button_current : :page_button), **own)) do
          (index + 1).to_s
        end
      end

      def ellipsis_button(index)
        render(Poetry::Ui::Button::Component.new(size: :"icon-sm", variant: :ghost, href: page_url(index + 1),
                                                 label: say(:go_to_page, page: index + 1), class: css(:page_ellipsis))) do
          say(:pagination_ellipsis)
        end
      end

      # The original's adaptive window: the first page, the run round the
      # current one, the last page, and an ellipsis for each stretch between.
      # [kind, index] pairs, kind :page or :ellipsis (its index the page it
      # jumps to).
      def pagination_items(index, count, limit)
        sibling = [ 0, (((limit.to_i.nonzero? || 3) - 3) / 2) ].max
        run = (sibling * 2) + 3
        return Array.new(count) { [ :page, _1 ] } if count <= run + 2

        if index <= sibling + 2
          Array.new(run) { [ :page, _1 ] } + [ [ :ellipsis, run ], [ :page, count - 1 ] ]
        elsif index >= count - sibling - 3
          [ [ :page, 0 ], [ :ellipsis, count - run - 1 ] ] + Array.new(run) { [ :page, count - run + _1 ] }
        else
          [ [ :page, 0 ], [ :ellipsis, index - sibling - 1 ] ] +
            Array.new((sibling * 2) + 1) { [ :page, index - sibling + _1 ] } +
            [ [ :ellipsis, index + sibling + 1 ], [ :page, count - 1 ] ]
        end
      end

      # --- markup ---

      def part_tag(name, part, own, attributes, base: nil, &block)
        inner = block ? helpers.capture(&block) : ""
        element_tag(name, inner, **part_attributes(part, own, attributes, base: base))
      end

      # A part's attributes: its slot and classes (base: in place of its
      # own), the caller's classes merged after them, its state, then the
      # caller's other attributes.
      def part_attributes(part, own, attributes, base: nil)
        attributes = attributes.transform_keys(&:to_s)
        given = attributes.delete("class")
        element_attributes(part, { "class" => classnames(base || css(part), given) }.merge(own).merge(attributes))
      end
    end
  end
end
