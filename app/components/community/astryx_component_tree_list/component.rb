# frozen_string_literal: true

module Community
  module AstryxComponentTreeList
    # A tree of rows built from data: a <ul role="tree"> whose rows are
    # <li role="treeitem"> elements, each row's children nested in a
    # <ul role="group"> inside it. A row with children draws a chevron
    # before its label and opens and shuts its group; rows indent 16px a
    # level, a row without children keeps the chevron's column so its
    # label lines up past its parent's, and a 1px guide runs down each open
    # group under its parent's chevron.
    #
    # items: is the tree, a list of hashes: id: and label: (required),
    # description:, start_content: and end_content: (markup), children: (a
    # list of the same), expanded: (its group open at first), selected:
    # (aria-selected, the accent tint), disabled:, href: and target: (the
    # row is a link), and button: true (the row is a button that
    # dispatches community--astryx-component-tree-list:activate with the
    # row's id). Every row renders on the server, a shut group hidden, and
    # the controller opens and shuts groups after that.
    #
    # The tree is one Tab stop: the first selected row, else the first row
    # that is not disabled. Arrows move over the rows that show, skipping
    # disabled ones; Right opens a shut row and then moves to its first
    # child, Left shuts an open row and then moves to its parent; Home and
    # End go to the first and last row; Enter and Space follow the row's
    # link or press its button, and open or shut any other row with
    # children; typing a label's first letters moves to it.
    #
    # Adapted from Astryx's TreeList (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/TreeList/ (TreeList.tsx, TreeListItem.tsx,
    # TreeListBranches.tsx, TreeListTypes.ts) and
    # packages/core/src/hooks/useTreeFocus.ts at v0.7.22. Its animated
    # layout, its touch press feedback and its per-row xstyle, className
    # and style are not ported.
    #
    # @example A file tree with one folder open
    #   <%= astryx_component_tree_list(label: "Files", items: [
    #         { id: "src", label: "src", expanded: true, children: [
    #           { id: "app", label: "App.tsx", href: file_path("app") },
    #           { id: "index", label: "index.tsx", href: file_path("index") }
    #         ] },
    #         { id: "readme", label: "README.md", href: file_path("readme") }
    #       ]) %>
    # @example Rows with icons, a count and a selected row, named by a header
    #   <%= astryx_component_tree_list(header: "Mailboxes", items: [
    #         { id: "inbox", label: "Inbox", expanded: true,
    #           start_content: poetry_icon(name: :inbox, class: "astryx-component-icon-sm"),
    #           end_content: poetry_badge(variant: :secondary) { "3" },
    #           children: [ { id: "unread", label: "Unread", button: true, selected: true } ] }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_tree_list

      DENSITIES = %i[compact balanced spacious].freeze
      VARIANTS = %i[line_guides no_guides].freeze
      KEYS = %i[id label description start_content end_content children expanded selected disabled href target button].freeze

      AGENT_RULES = [
        "Give the tree items: as data, a list of hashes with id: and label:, nesting rows under children:.",
        "Name the tree with header: (visible) or label: (aria-label).",
        "A row's action is href: (a link) or button: true (the activate event); a row with children and neither opens and shuts.",
        "Seed what is open with expanded: true and the current row with selected: true; the controller keeps what a person opens.",
        "start_content: and end_content: take markup: poetry_icon(..., class: \"astryx-component-icon-sm\"), a poetry_badge."
      ].freeze

      use_stimulus do
        on :root do
          controller(:"community--astryx-component-tree-list") do
            register
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :tree do
          controller(:"community--astryx-component-tree-list") do
            target :tree
            action :keydown, on: :keydown
            action :focused, on: :focusin
            action :press, on: :click
            action :auxpress, on: :auxclick
          end
        end
      end

      option :items, ActiveModel::Type::Value.new, default: [],
                                                   doc: "The rows: hashes of id:, label:, description:, start_content:, end_content:, " \
                                                        "children:, expanded:, selected:, disabled:, href:, target: and button:."
      option :density, :symbol, default: :balanced, doc: "The rows' block padding: compact 4px, balanced 8px, spacious 12px."
      option :variant, :symbol, default: :line_guides,
                                doc: "line_guides draws a guide down each open group; no_guides keeps the indent alone."
      option :header, :string, doc: "Body text above the tree, which names it."
      option :label, :string, doc: "The tree's aria-label when it has no header."

      renders_one :heading, doc: "Rich content above the tree in place of header: (a heading, a label with an icon); it names the tree."

      validates :density, inclusion: { in: DENSITIES }
      validates :variant, inclusion: { in: VARIANTS }

      part "astryx-component-tree-list", "The wrapper: the header above the tree",
           states: {
             "data-density" => { condition: "always", values: DENSITIES.map(&:to_s) },
             "data-variant" => { condition: "always", values: %w[line-guides no-guides] },
             "data-expandable" => "set when a row has children: a row without them keeps the chevron's column"
           }
      part "astryx-component-tree-list-header", "The header, which the tree's aria-labelledby names"
      part "astryx-component-tree-list-tree", "The <ul role=tree>, the one Tab stop's keys and clicks"
      part "astryx-component-tree-list-item", "A row's <li role=treeitem>: aria-level, posinset, setsize, expanded, selected and disabled",
           states: { "data-tree-id" => { condition: "always - the row's id: in the controller's events" } }
      part "astryx-component-tree-list-row-wrapper", "Holds the row with half the row gap above and below; its guide when it is a group's last row"
      part "astryx-component-tree-list-row", "The painted row: its fill, its press and its focus ring",
           states: {
             "data-interactive" => "a link, a button or a row with children: the pointer and the hover tint",
             "data-selected" => "selected: true, the accent tint",
             "data-disabled" => "disabled: true, at half strength",
             "data-leaf" => "a row without children"
           }
      part "astryx-component-tree-list-content", "The row's content, indented for its level"
      part "astryx-component-tree-list-chevron", "The chevron button of a row with children, tabindex -1"
      part "astryx-component-tree-list-start", "The start content"
      part "astryx-component-tree-list-action", "The label and description: a link with href:, a button with button: true, else a span"
      part "astryx-component-tree-list-label", "The label, which names the row"
      part "astryx-component-tree-list-description", "The description, which describes the row"
      part "astryx-component-tree-list-end", "The end content, at the row's end"
      part "astryx-component-tree-list-group", "A row's children, <ul role=group>, hidden while the row is shut"

      # One row of items:, its children read the same way.
      # @api private
      Entry = Struct.new(*KEYS, keyword_init: true) do
        # Whether the row has children to open and shut.
        def parent? = children.any?

        # A link, a button or a row with children answers a press.
        def interactive? = href.present? || button || parent?
      end

      # The wrapper: the header, then the tree.
      # @api private
      def call
        parts = []
        parts << element_tag(:div, heading? ? heading.to_s : header, **element_attributes(:header, { "id" => header_id })) if header?
        parts << element_tag(:ul, safe_join(rows(entries)), **element_attributes(:tree, tree_attributes))
        element_tag(:div, safe_join(parts), **root_attributes)
      end

      # The wrapper's attributes: its density, its guides, and whether a
      # row has children.
      def root_attributes
        attrs = { "data-density" => density.to_s, "data-variant" => variant.to_s.dasherize }
        attrs["data-expandable"] = "" if entries.any?(&:parent?)
        super(attrs)
      end

      private

      # The tree's name: the header, else label:.
      def tree_attributes
        attrs = { "role" => "tree" }
        if header?
          attrs["aria-labelledby"] = header_id
        elsif label.present?
          attrs["aria-label"] = label
        end
        attrs
      end

      def header? = header.present? || heading?

      def tree_id = @tree_id ||= poetry_instance_id("astryx-component-tree-list")

      def header_id = @header_id ||= "#{tree_id}-header"

      # items: as rows, each hash's keys checked.
      def entries
        @entries ||= read(items)
      end

      def read(list)
        raise ArgumentError, "astryx_component_tree_list items: must be a list of hashes, for example [{ id: \"docs\", label: \"Docs\" }]" unless list.is_a?(Array)

        list.map do |item|
          given = item.to_h.symbolize_keys
          unknown = given.keys - KEYS
          raise ArgumentError, "astryx_component_tree_list items take #{KEYS.join(", ")}; not #{unknown.join(", ")}" if unknown.any?
          raise ArgumentError, "astryx_component_tree_list items need id: and label:" if given[:id].blank? || given[:label].blank?

          Entry.new(**given.merge(id: given[:id].to_s, children: read(given[:children] || [])))
        end
      end

      # Every row in document order, each with whether a shut row above
      # hides it.
      def walk(list = entries, hidden: false, into: [])
        list.each do |entry|
          into << [ entry, hidden ]
          walk(entry.children, hidden: hidden || !entry.expanded, into:)
        end
        into
      end

      # The row Tab lands on: the first selected row that is not disabled,
      # when it shows; else the first row that shows and is not disabled.
      def tab_stop
        return @tab_stop if defined?(@tab_stop)

        rows = walk
        selected = rows.find { |entry, _| entry.selected && !entry.disabled }
        @tab_stop = if selected && !selected[1]
                      selected[0]
        else
                      rows.find { |entry, hidden| !hidden && !entry.disabled }&.first
        end
      end

      def rows(list, level = 0)
        list.each_with_index.map { |entry, index| row(entry, level, index, list.size) }
      end

      # One <li role=treeitem>: its row, then its children's group.
      def row(entry, level, index, size)
        ids = row_ids
        attrs = {
          "role" => "treeitem", "aria-labelledby" => ids[:label], "aria-level" => (level + 1).to_s,
          "aria-posinset" => (index + 1).to_s, "aria-setsize" => size.to_s,
          "tabindex" => entry.equal?(tab_stop) ? "0" : "-1", "data-tree-id" => entry.id
        }
        attrs["aria-describedby"] = ids[:description] if entry.description.present?
        attrs["aria-expanded"] = entry.expanded.present?.to_s if entry.parent?
        attrs["aria-selected"] = "true" if entry.selected
        attrs["aria-disabled"] = "true" if entry.disabled
        parts = [ element_tag(:div, painted_row(entry, ids), **element_attributes(:row_wrapper)) ]
        parts << group(entry, level) if entry.parent?
        element_tag(:li, safe_join(parts), **element_attributes(:item, attrs))
      end

      def row_ids
        @row_count = (@row_count || 0) + 1
        { label: "#{tree_id}-#{@row_count}-label", description: "#{tree_id}-#{@row_count}-description" }
      end

      # The painted row: its state for the stylesheet, its content indented.
      def painted_row(entry, ids)
        state = {}
        state["data-interactive"] = "" if entry.interactive?
        state["data-selected"] = "" if entry.selected
        state["data-disabled"] = "" if entry.disabled
        state["data-leaf"] = "" unless entry.parent?
        parts = [ chevron(entry), slot(:start, entry.start_content), action(entry, ids), slot(:end, entry.end_content) ]
        element_tag(:div, element_tag(:div, safe_join(parts.compact), **element_attributes(:content)), **element_attributes(:row, state))
      end

      # The chevron of a row with children: a button out of the Tab order,
      # the row being the stop; it turns a quarter while the row is open.
      def chevron(entry)
        return unless entry.parent?

        attrs = { "type" => "button", "tabindex" => "-1", "aria-expanded" => entry.expanded.present?.to_s,
                  "aria-label" => t("community.astryx_component_tree_list.toggle", default: "Toggle children") }
        attrs["aria-disabled"] = "true" if entry.disabled
        glyph = render(Poetry::Ui::Icon::Component.new(name: :"chevron-right", class: css(:chevron_glyph)))
        element_tag(:button, glyph, **element_attributes(:chevron, attrs))
      end

      def slot(part, markup)
        element_tag(:span, markup, **element_attributes(part)) if markup.present?
      end

      # The label and description: a link with href: (an anchor with no
      # address while disabled), a button with button: true, else text.
      # The row is the Tab stop, so neither link nor button is one.
      def action(entry, ids)
        text = [ element_tag(:span, entry.label, **element_attributes(:label, { "id" => ids[:label] })) ]
        if entry.description.present?
          text << element_tag(:span, entry.description, **element_attributes(:description, { "id" => ids[:description] }))
        end
        named = { "aria-labelledby" => ids[:label] }
        named["aria-describedby"] = ids[:description] if entry.description.present?
        tag, attrs = action_tag(entry)
        attrs = attrs.merge(named, "tabindex" => "-1") unless tag == :span
        element_tag(tag, safe_join(text), **element_attributes(:action, attrs))
      end

      def action_tag(entry)
        if entry.href.present? && entry.disabled
          [ :a, { "role" => "link", "aria-disabled" => "true" } ]
        elsif entry.href.present?
          [ :a, { "href" => entry.href, "target" => entry.target.presence }.compact ]
        elsif entry.button
          attrs = { "type" => "button" }
          attrs["aria-disabled"] = "true" if entry.disabled
          [ :button, attrs ]
        else
          [ :span, {} ]
        end
      end

      # A row's children, hidden while the row is shut.
      def group(entry, level)
        attrs = { "role" => "group" }
        attrs["hidden"] = true unless entry.expanded
        element_tag(:ul, safe_join(rows(entry.children, level + 1)), **element_attributes(:group, attrs))
      end
    end
  end
end
