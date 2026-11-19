# frozen_string_literal: true

module Community
  module ManifestTable
    # A data table for chat interfaces, in two display modes. Inline is a
    # compact card: a title bar with icon actions and an expand button, the
    # first max_rows rows (a table from the sm breakpoint, a stack of cards
    # below it), sortable headers, none/single/multi row selection with a
    # select-all box, and a footer with "+N more", the data's timestamp and
    # a refresh button. Fullscreen fills its container: Filter (conditions
    # over the columns) and Sort popovers, labelled action buttons, pages of
    # fifteen rows and a "records found" footer. The server renders the rows
    # and the first selection; sorting, selection, filters and pages run in
    # the browser. Copy, Download, Share, Refresh and Expand dispatch
    # community--manifest-table:<action> events for the page to act on.
    #
    # Adapted from manifest/table (MIT, Copyright (c) 2026 MNFST, Inc),
    # https://github.com/mnfst/manifest.
    #
    # @example API usage, sortable
    #   <%= manifest_table(title: "API usage", columns: [
    #         { header: "Model", accessor: "model", sortable: true },
    #         { header: "Total Tokens", accessor: "totalTokens", sortable: true, align: "right" }],
    #       rows: [{ model: "gpt-5", totalTokens: 2_267_482 }]) %>
    # @example A cell of your own markup
    #   <%= manifest_table(columns: [
    #         { header: "Plan", accessor: "plan", render: ->(plan) { poetry_badge(variant: :secondary) { plan } } }],
    #       rows: [{ plan: "Team" }]) %>
    class Component < Poetry::Core::Component
      helper :manifest_table

      SELECTABLE = %i[none single multi].freeze
      DISPLAY_MODES = %i[inline pip fullscreen].freeze
      ACTIONS = %w[copy download share].freeze
      OPERATORS = [ %w[contains contains], %w[equals equals], [ "startsWith", "starts with" ], [ "endsWith", "ends with" ],
                    [ "isEmpty", "is empty" ], [ "isNotEmpty", "is not empty" ] ].freeze
      PAGE_SIZE = 15
      CONDITIONS = 5
      HEIGHT = 458

      DEMO_COLUMNS = [
        { header: "Name", accessor: "name" },
        { header: "Email", accessor: "email" },
        { header: "Status", accessor: "status" }
      ].freeze
      DEMO_ROWS = [
        { name: "John Doe", email: "john@example.com", status: "Active" },
        { name: "Jane Smith", email: "jane@example.com", status: "Pending" },
        { name: "Bob Johnson", email: "bob@example.com", status: "Active" }
      ].freeze

      Column = Struct.new(:header, :accessor, :sortable, :width, :align, :render, keyword_init: true)

      AGENT_RULES = [
        "columns: is a list of { header:, accessor:, sortable:, width:, align: } (accessor may be a dot path); rows: a list of hashes. With neither, the demo people show.",
        "A column's render: is a lambda that answers the cell for a value, ->(value, row, index); sorting, filters and the action payloads still read the value. " \
        "Below sm a row is one button, so answer text, badges and icons, never a link or a button.",
        "actions: names the buttons, from copy (selectable: :single), download and share (selectable: :multi); each dispatches community--manifest-table:<action> with { rows }.",
        "refreshable: true enables Refresh (community--manifest-table:refresh); the inline expand button dispatches community--manifest-table:expand. The host switches display_mode."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-table" do
            register
            value :selectable, from: :selectable_name
            value :fullscreen, from: :fullscreen?
            value :max_rows
            value :page_size, PAGE_SIZE
            value :records, from: :records
            action :select_all, on: "poetry:checkbox:change"
          end
        end
        on :row do
          controller :"community--manifest-table" do
            target :row
            action :pick, on: %i[click keydown]
          end
        end
        on :head do
          controller :"community--manifest-table" do
            target :head
            action :sort, on: %i[click keydown]
          end
        end
        on :act do
          controller :"community--manifest-table" do
            action :act, on: :click
          end
        end
        on :page do
          controller :"community--manifest-table" do
            action :turn, on: :click
          end
        end
      end

      option :columns, ActiveModel::Type::Value.new,
             doc: "The columns: { header:, accessor:, sortable:, width:, align: (left, center, right), render: (a lambda that answers the cell) }."
      option :rows, ActiveModel::Type::Value.new, doc: "The rows, each a hash read through the columns' accessors."
      option :title, :string, doc: "The title in the header bar."
      option :title_image, :string, doc: "An image URL shown beside the title."
      option :last_updated, ActiveModel::Type::Value.new, doc: "When the data was fetched (a Time or a parseable string), shown as 'Data as of ...'."
      option :total_rows, :integer, doc: "The full row count, for '+N more' when rows: holds only a first batch."
      option :actions, ActiveModel::Type::Value.new, default: [].freeze, doc: "The action buttons to show: any of copy, download, share."
      option :refreshable, :boolean, default: false, doc: "Enables the Refresh button (it dispatches community--manifest-table:refresh)."
      option :selectable, :symbol, default: :none, doc: "Row selection: none, single or multi."
      option :empty_message, :string, default: "No data available", doc: "Shown when there are no rows."
      option :sticky_header, :boolean, default: false, doc: "Pins the column headers while the rows scroll (inline)."
      option :compact, :boolean, default: false, doc: "Shorter rows."
      option :show_header, :boolean, default: true, doc: "Shows the title bar (inline)."
      option :show_footer, :boolean, default: true, doc: "Shows the footer (inline)."
      option :max_rows, :integer, default: 5, doc: "How many rows the inline card shows."
      option :display_mode, :symbol, default: :inline, doc: "inline (the card; pip renders the same) or fullscreen (filters, sort, pages)."
      option :loading, :boolean, default: false, doc: "Shows skeleton rows instead of data."
      option :selected, ActiveModel::Type::Value.new, doc: "The row index (or list of indexes) selected on first render."

      validates :selectable, inclusion: { in: SELECTABLE }
      validates :display_mode, inclusion: { in: DISPLAY_MODES }

      part "manifest-table", "The root: the inline card, or the fullscreen panel"
      part "manifest-table-header", "The title bar with the title, icon and actions"
      part "manifest-table-row", "One row (a table row, or a card below sm) | states: data-selected"
      part "manifest-table-footer", "The footer with the count, the timestamp and Refresh"
      part "manifest-table-pagination", "Fullscreen paging: the range and Previous/Next"

      def root_attributes
        super({ "data-mode" => fullscreen? ? "fullscreen" : "inline", "data-selectable" => selectable_name,
                "data-compact" => compact.to_s })
      end

      private

      def fullscreen? = display_mode == :fullscreen
      def selectable_name = selectable.to_s
      def selecting? = selectable != :none

      def column_defs
        @column_defs ||= Array(columns.nil? ? DEMO_COLUMNS : columns).map do |column|
          column = column.to_h.symbolize_keys
          unless column[:render].nil? || column[:render].respond_to?(:call)
            raise ArgumentError, "ManifestTable: a column's render: is a lambda, ->(value, row, index)"
          end

          Column.new(header: column[:header].to_s, accessor: column[:accessor].to_s, sortable: column[:sortable] == true,
                     width: column[:width], align: column[:align]&.to_s, render: column[:render])
        end
      end

      def row_list = @row_list ||= Array(rows.nil? && columns.nil? ? DEMO_ROWS : rows).map { _1.to_h.deep_stringify_keys }

      def value_at(row, accessor) = accessor.split(".").reduce(row) { |value, key| value.is_a?(Hash) ? value[key] : nil }

      # Each row's values by accessor, for the browser's sort, filters and
      # action payloads.
      def records = row_list.map { |row| column_defs.to_h { [ _1.accessor, value_at(row, _1.accessor) ] } }

      # A cell: what the column's render: answers for the value, or the
      # value as text, a number with its delimiters.
      def display(row, column, index)
        value = value_at(row, column.accessor)
        return rendered(column.render, value, row, index) if column.render

        value.is_a?(Numeric) ? number_with_delimiter(value) : value.to_s
      end

      # render: is given the value, then the row and its index when it
      # takes them.
      def rendered(callable, value, row, index)
        given = [ value, row.with_indifferent_access, index ]
        callable.call(*(callable.arity.negative? ? given : given.first(callable.arity.clamp(1, 3))))
      end

      def visible_count = fullscreen? ? PAGE_SIZE : max_rows
      def shown?(index) = index < visible_count

      def chosen
        @chosen ||= begin
          ids = Array(selected).map(&:to_i).select { _1.between?(0, row_list.size - 1) }.uniq
          selectable == :single ? ids.first(1) : (selectable == :multi ? ids : [])
        end
      end

      def chosen?(index) = chosen.include?(index)

      def all_chosen?
        visible = [ row_list.size, visible_count ].min
        visible.positive? && chosen.size == visible
      end

      def action?(name)
        list = Array(actions).map(&:to_s) & ACTIONS
        case name
        when "copy" then selectable == :single && list.include?("copy")
        else selectable == :multi && list.include?(name)
        end
      end

      def more_count
        count = total_rows ? total_rows - max_rows : row_list.size - max_rows
        count.positive? ? count : 0
      end

      def timestamp
        time = last_updated.is_a?(String) ? Time.zone.parse(last_updated) : last_updated
        time&.strftime("%b %-d, %Y, %-l:%M %p")
      rescue ArgumentError
        nil
      end

      def scroller_style
        "max-height: calc(#{HEIGHT}px - #{show_header ? 57 : 0}px - #{show_footer ? 41 : 0}px)"
      end

      def total_pages = (row_list.size / PAGE_SIZE.to_f).ceil
      def range_text = "Showing 1-#{[ PAGE_SIZE, row_list.size ].min} of #{row_list.size} rows"

      def cell_class(column, index)
        class_names(css(:cell), css(:center) => column.align == "center", css(:right) => column.align == "right",
                    css(:first_cell) => index.zero?)
      end

      def head_attributes(column)
        attributes = { class: class_names(css(:head), css(:right) => column.align == "right", css(:sortable) => column.sortable),
                       style: (column.width && "width: #{column.width}"), role: "columnheader" }
        return attributes unless column.sortable

        attributes.merge(role: "columnheader button", tabindex: 0, "data-key": column.accessor, "data-sort": "",
                         **stimulus_attributes_for(:head))
      end

      def row_attributes(index, tag)
        attributes = { "data-slot": "manifest-table-row", "data-index": index, "data-selected": chosen?(index).to_s,
                       hidden: !shown?(index), **stimulus_attributes_for(:row) }
        if tag == :tr
          attributes.merge(class: class_names(css(:row), css(:row_selectable) => selecting?), "aria-selected": (chosen?(index).to_s if selecting?),
                           tabindex: (0 if selecting?))
        else
          attributes.merge(type: "button", disabled: !selecting?, class: class_names(css(:card), css(:card_selectable) => selecting?),
                           "aria-pressed": (chosen?(index).to_s if selecting?))
        end
      end

      def icon(name, part = :icon) = render(Poetry::Ui::Icon::Component.new(name:, class: css(part)))

      def icon_button(name, label, act)
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-sm", label:, disabled: chosen.empty?, class: css(:icon_button),
                                                 "data-act": act, **stimulus_attributes_for(:act))) { icon(name) }
      end

      def labelled_button(name, label, act)
        render(Poetry::Ui::Button::Component.new(variant: :outline, size: :sm, disabled: chosen.empty?, "data-act": act,
                                                 **stimulus_attributes_for(:act))) do
          safe_join([ icon(name, :button_icon), label ])
        end
      end
    end
  end
end
