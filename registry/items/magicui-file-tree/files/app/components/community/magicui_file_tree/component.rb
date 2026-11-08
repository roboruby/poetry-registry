# frozen_string_literal: true

module Community
  module MagicuiFileTree
    # A file tree: folders that open and close with a folder icon that
    # opens with them, files beneath, a faint guide line down each open
    # folder, and the selected row tinted. Folders sort first, then names
    # in natural order. Clicking a row selects it; clicking a folder also
    # opens or closes it. Each folder is a Poetry Collapsible, so the
    # open state, aria-expanded and the height animation are its own.
    #
    # Adapted from magicui/file-tree (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A project's files with one file selected
    #   <%= magicui_file_tree(elements: [
    #         { id: "src", name: "src", children: [
    #           { id: "app", name: "app.rb" }, { id: "lib", name: "lib", children: [] }
    #         ] }
    #       ], initial_selected_id: "app") %>
    class Component < Poetry::Core::Component
      helper :magicui_file_tree

      SORTS = %i[default none].freeze
      DIRS = %i[ltr rtl].freeze

      AGENT_RULES = [
        "elements: is a list of hashes: id:, name:, type: (\"file\" or \"folder\", else a folder is what has children:), " \
        "selectable: (false disables the row) and children:.",
        "initial_selected_id: selects a row and opens its folders; initial_expanded_items: opens folders by id.",
        "Selection is client state: listen for community--magicui-file-tree:select (detail.value is the id)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-file-tree" do
            register
            action :select, on: :click
          end
        end
      end

      option :elements, ActiveModel::Type::Value.new, required: true,
                                                      doc: "The tree: hashes with id:, name:, type:, selectable: and children:."
      option :initial_selected_id, :string, doc: "The id selected at first; its folders render open."
      option :initial_expanded_items, ActiveModel::Type::Value.new, default: [], doc: "The ids of the folders open at first."
      option :indicator, :boolean, default: true, doc: "Draws the guide line down each open folder."
      option :sort, :symbol, default: :default, doc: "default puts folders first, then names in natural order; none keeps the given order."
      option :open_icon, :string, default: "folder-open", doc: "The lucide icon of an open folder."
      option :close_icon, :string, default: "folder", doc: "The lucide icon of a closed folder."
      option :file_icon, :string, default: "file", doc: "The lucide icon of a file."
      option :dir, :symbol, default: :ltr, doc: "The writing direction, ltr or rtl."

      validates :sort, inclusion: { in: SORTS }
      validates :dir, inclusion: { in: DIRS }

      part "magicui-file-tree", "The tree root, which owns the selection"
      part "magicui-file-tree-folder", "One folder: a Collapsible holding its row and its children",
           states: { "data-open" => "the folder is open" }
      part "magicui-file-tree-file", "One file row",
           states: { "data-selected" => "the row is selected (folder rows too)" }
      part "magicui-file-tree-indicator", "The guide line down an open folder"

      Node = Struct.new(:id, :name, :folder, :selectable, :children, keyword_init: true)

      def root_attributes
        super({ "dir" => dir.to_s })
      end

      private

      def nodes = @nodes ||= arrange(Array(elements))

      def render_nodes(list)
        safe_join(list.map { |node| node.folder ? render_folder(node) : render_file(node) })
      end

      def render_folder(node)
        collapsible = Poetry::Ui::Collapsible::Component.new(open: expanded.include?(node.id), content_class: css(:panel),
                                                             class: css(:folder), "data-slot": "magicui-file-tree-folder")
        render(collapsible) do |folder|
          folder.with_trigger(compose: true) do |wiring|
            content_tag(:button, safe_join([ icon(close_icon, css(:closed_icon)), icon(open_icon, css(:open_icon)), tag.span(node.name) ]),
                        type: "button", class: css(:folder_row), **row_attributes(node, wiring))
          end
          safe_join([ (element_tag(:div, "", class: css(:indicator), "aria-hidden": "true", "data-slot": "magicui-file-tree-indicator") if indicator),
                     tag.div(render_nodes(node.children), class: css(:children)) ].compact)
        end
      end

      def render_file(node)
        content_tag(:button, safe_join([ icon(file_icon, css(:icon)), tag.span(node.name) ]),
                    type: "button", class: css(:file_row), **row_attributes(node, { data: { slot: "magicui-file-tree-file" } }))
      end

      def row_attributes(node, wiring)
        selected = node.selectable && node.id == initial_selected_id.to_s
        wiring.merge(data: wiring.fetch(:data, {}).merge(value: node.id, magicui_file_tree_row: "", selected: ("" if selected)).compact,
                     "aria-current": ("true" if selected), disabled: !node.selectable).compact
      end

      def icon(name, classes) = render(Poetry::Ui::Icon::Component.new(name: name.to_sym, class: classes))

      # The open folders: the ones named, plus the path down to the
      # selected row (the row itself only when it is selectable).
      def expanded
        @expanded ||= Array(initial_expanded_items).map(&:to_s).to_set | selected_path
      end

      def selected_path
        return [] if initial_selected_id.blank?

        walk = lambda do |list, path|
          list.each do |node|
            here = path + [ node ]
            return node.selectable ? here.map(&:id) : path.map(&:id) if node.id == initial_selected_id.to_s

            found = walk.call(node.children, here)
            return found if found
          end
          nil
        end
        walk.call(nodes, []) || []
      end

      def arrange(list)
        built = list.map do |element|
          element = element.to_h.symbolize_keys
          children = element[:children]
          folder = element[:type] ? element[:type].to_s == "folder" : children.is_a?(Array)
          Node.new(id: element.fetch(:id).to_s, name: element.fetch(:name).to_s, folder:,
                   selectable: element.fetch(:selectable, true) != false, children: arrange(Array(children)))
        end
        sort == :none ? built : built.sort_by { |node| [ node.folder ? 0 : 1, natural_key(node.name) ] }
      end

      # Digits compare as numbers and letters without case, as Intl.Collator(numeric: true) does.
      def natural_key(name)
        name.downcase.scan(/\d+|\D+/).map { |chunk| chunk.match?(/\A\d/) ? [ 0, chunk.to_i, "" ] : [ 1, 0, chunk ] }
      end
    end
  end
end
