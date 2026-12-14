# frozen_string_literal: true

module Community
  module ReuiFilters
    # The field picker: the cascader over the field tree, inline, one level
    # at a time, searching every level below the one on screen, with no
    # check gutter since nothing stays chosen. A branch opens its level and
    # carries its count; a leaf is picked, which adds the rule (or moves a
    # builder row to that field). The controller clones it into the Add
    # filter popover, or a builder row's field popover opened at the
    # row's own level.
    #
    # Adapted from ReUI's filters builder (MIT, Copyright (c) 2025
    # Keenthemes Inc), https://github.com/keenthemes/reui.
    module FieldPicker
      private

      def field_picker(id)
        cascader = Community::ReuiCascader::Component.new(id: id, items: picker_nodes(fields_tree), inline: true,
                                                          indicator: false, search_scope: :deep,
                                                          close_on_select: false, reveal_selected: false,
                                                          "data-reui-filters-menu" => "fields")
        render(cascader) do |picker|
          picker.panel do
            safe_join([ picker.nav { picker.input(placeholder: word(:search_fields)) }, picker.breadcrumb,
                        picker.empty, picker.list { picker.rows }, picker.status ])
          end
        end
      end

      # The field tree as the cascader's nodes, each valued by its path.
      def picker_nodes(fields)
        fields.map do |field|
          node = { value: field["path"].to_json, label: field["label"], icon: field["icon"],
                   description: field["description"], keywords: field["keywords"], disabled: field["disabled"] }
          if Schema.branch?(field)
            node[:children] = picker_nodes(field["fields"])
            node[:count] = field["count"] || field["fields"].size
          end
          node.compact
        end
      end
    end
  end
end
