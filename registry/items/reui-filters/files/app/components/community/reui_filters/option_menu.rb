# frozen_string_literal: true

module Community
  module ReuiFilters
    # The one list a person picks from: the condition menu, a field's
    # options and True or False. It is the cascader run flat and inline: a
    # search field (visually hidden with searchable: false, still holding
    # the keyboard) over the rows, a check or a box on a picked one. The
    # controller clones it into the popover that opens, stacking the picks
    # first when the field pins them and marking the rule's value.
    #
    # Adapted from ReUI's filters menu (MIT, Copyright (c) 2025 Keenthemes
    # Inc), https://github.com/keenthemes/reui.
    module OptionMenu
      private

      # rows: [{ value:, label:, icon:, description:, keywords:, exclusive:, disabled: }]
      def option_menu(id, rows, kind:, multiple: false, placeholder: nil)
        nodes = rows.map do |row|
          { value: row[:value].to_s, label: row[:label].to_s, icon: row[:icon], description: row[:description],
            keywords: row[:keywords], disabled: row[:disabled], exclusive: row[:exclusive] }.compact
        end
        cascader = Community::ReuiCascader::Component.new(id: id, items: nodes, inline: true, multiple: multiple,
                                                          close_on_select: false, reveal_selected: false,
                                                          "data-reui-filters-menu" => kind)
        render(cascader) do |list|
          list.panel do
            safe_join([ list.nav { list.input(show_back: false, placeholder: placeholder || word(:search_options)) },
                        list.empty, list.list { list.rows { |node| row_label(node) } }, list.status ])
          end
        end
      end

      # A row's words: an exclusive row says, before the press, that it
      # cannot be combined with the others (its rule is only drawn).
      def row_label(node)
        return node[:label] unless node[:exclusive] && word(:exclusive_hint).present?

        safe_join([ node[:label], element_tag(:span, ", #{word(:exclusive_hint)}", class: "sr-only") ])
      end
    end
  end
end
