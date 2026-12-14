# frozen_string_literal: true

module Community
  module ReuiFilters
    # The field schema and the operator catalog, shared by the server's
    # render and the JSON the controller reads. A field is a hash: id:,
    # label:, and either fields: (a branch the picker drills into) or a
    # type: (text, number, range, select, multiselect, boolean) that picks
    # its operators and its editor. A rule stores the field's whole path.
    #
    # Adapted from ReUI's filters types, operators and i18n (MIT,
    # Copyright (c) 2025 Keenthemes Inc), https://github.com/keenthemes/reui.
    module Schema
      # The token a template's ids hold, replaced by the controller on each clone.
      TOKEN = "__RID__"
      TYPES = %w[text number range select multiselect boolean].freeze

      # Each type's operators: value, arity (one, many, range or none) and
      # the operator that means the opposite, which Negate swaps to.
      CATALOG = {
        "text" => [ %w[contains one not_contains], %w[not_contains one contains], [ "starts_with", "one", nil ],
                    [ "ends_with", "one", nil ], %w[is one is_not], %w[is_not one is], %w[empty none not_empty],
                    %w[not_empty none empty] ],
        "number" => [ %w[eq one neq], %w[neq one eq], %w[gt one lte], %w[gte one lt], %w[lt one gte], %w[lte one gt],
                      %w[between range not_between], %w[not_between range between], %w[empty none not_empty],
                      %w[not_empty none empty] ],
        "range" => [ %w[between range not_between], %w[not_between range between], %w[empty none not_empty],
                     %w[not_empty none empty] ],
        "select" => [ %w[is one is_not], %w[is_not one is], %w[is_any_of many is_none_of], %w[is_none_of many is_any_of],
                      %w[empty none not_empty], %w[not_empty none empty] ],
        "multiselect" => [ %w[has_any_of many has_none_of], [ "has_all_of", "many", nil ], %w[has_none_of many has_any_of],
                           %w[empty none not_empty], %w[not_empty none empty] ],
        "boolean" => [ %w[is one is_not], %w[is_not one is], %w[empty none not_empty], %w[not_empty none empty] ]
      }.freeze

      OPERATOR_LABELS = {
        "contains" => "contains", "not_contains" => "does not contain", "starts_with" => "starts with",
        "ends_with" => "ends with", "is" => "is", "is_not" => "is not", "is_any_of" => "is any of",
        "is_none_of" => "is none of", "has_any_of" => "has any of", "has_all_of" => "has all of",
        "has_none_of" => "has none of", "eq" => "equals", "neq" => "does not equal", "gt" => "is greater than",
        "gte" => "is greater than or equal to", "lt" => "is less than", "lte" => "is less than or equal to",
        "between" => "is between", "not_between" => "is not between", "empty" => "is empty",
        "not_empty" => "is not empty"
      }.freeze

      # The chrome's words, %{name} filled in where a sentence takes one.
      LABELS = {
        add_filter: "Add filter", advanced_filter: "Advanced filter", builder_empty: "No filters yet",
        builder_empty_hint: "Add a filter to narrow down what you see.", add_condition: "Add filter",
        add_condition_group: "Add group", add_to_group: "Add filter to this group", remove_group: "Remove group",
        wrap_in_group: "Wrap in group", ungroup: "Ungroup", move_to_top_level: "Move to top",
        move_to_group: "Move to group %{position}", move_up: "Move up", move_down: "Move down", reorder: "Reorder",
        reorder_hint: "Press Alt with Arrow Up or Arrow Down to reorder",
        group_all: "All of the following are true...", group_any: "Any of the following are true...",
        group_placeholder: "Drag filters here", row_label: "%{condition}, level %{depth}",
        group_label: "%{description} level %{depth}", group_added: "Group added", group_removed: "Group removed",
        reorder_announcement: "%{label} moved to position %{position} of %{total}", clear_all: "Clear all",
        group_menu: "Group options", search_fields: "Search attributes...", search_operators: "Search operators...",
        search_options: "Search...", clear: "Clear", apply: "Apply", discard: "Discard changes", empty: "No results",
        where: "Where", and: "And", or: "Or", combinator_label: "%{word}, change combinator", duplicate: "Duplicate",
        negate: "Negate", remove: "Remove", chip_menu: "%{field} filter options", filters_label: "Filters",
        path_separator: " > ", value_placeholder: "enter text...", select_placeholder: "Select...",
        no_value: "no value", select_condition: "Select condition", incomplete: "incomplete filter",
        exclusive_hint: "cannot be combined with the other options",
        exclusive_announcement: "%{label} selected. %{count} other selections cleared.", fields_label: "Attributes",
        count_one: "1 filter applied", count_other: "%{count} filters applied", value_count: "%{count} selected",
        value_detail: "%{summary}: %{values}", value_range: "%{from} to %{to}", range_from: "%{field} from",
        range_to: "%{field} to", range_separator: "to", negated: "not %{operator}", true: "True", false: "False"
      }.freeze

      module_function

      # The fields as plain hashes with string keys, each knowing its path.
      def normalize_fields(fields, parent = [])
        Array(fields).map do |given|
          field = given.to_h.transform_keys(&:to_s)
          path = parent + [ field.fetch("id").to_s ]
          field.merge("id" => field["id"].to_s, "label" => field.fetch("label").to_s, "path" => path,
                      "fields" => field["fields"] ? normalize_fields(field["fields"], path) : nil,
                      "options" => field["options"]&.map { _1.to_h.transform_keys(&:to_s) })
        end
      end

      # Every field, depth first.
      def each_field(fields, &block)
        fields.each do |field|
          yield field
          each_field(field["fields"], &block) if field["fields"]
        end
      end

      def branch?(field) = field["fields"].present?

      # A field a rule can stand on: a leaf that is not disabled.
      def pickable?(field) = !branch?(field) && !field["disabled"]

      def type_of(field) = TYPES.include?(field["type"].to_s) ? field["type"].to_s : "text"

      # The operators a field offers, its own operators: first.
      def operators(field, labels)
        given = field["operators"]
        return given.map { |op| op.to_h.transform_keys(&:to_s).reverse_merge("arity" => "one") } if given

        CATALOG.fetch(type_of(field)).map do |value, arity, inverse|
          { "value" => value, "label" => labels.fetch(value, value), "arity" => arity, "inverse" => inverse }
        end
      end

      def option_backed?(field) = %w[select multiselect].include?(field["type"].to_s) || field["options"].present?

      # The arity of a rule's operator: none, one, many or range.
      def arity(operator) = operator ? operator["arity"].to_s.presence || "one" : "one"

      # Whether the value cell of the builder is a box typed into in place:
      # a plain text or number field, one value, no display of its own.
      def inline_value?(field, operator)
        return false if field["editor"] || option_backed?(field) || custom_display?(field)
        return false unless %w[text number].include?(type_of(field))

        arity(operator) == "one"
      end

      def custom_display?(field) = field["display"].present? || field["unit"].present? || field["value_labels"].present?

      # A path's chain of fields, root first.
      def chain(index, path)
        path.each_index.filter_map { |at| index[key(path.first(at + 1))] }
      end

      def key(path) = Array(path).join("\u001f")

      # The chain shortened by pathCollapse: "start" keeps the last
      # max names behind an ellipsis, "middle" the first and the last
      # max - 1 around one.
      def collapse(chain, mode, max)
        max = [ max.to_i, 1 ].max
        return chain.map { [ :field, _1 ] } if mode.to_s == "none" || chain.size <= max

        if mode.to_s == "middle" && max > 1
          [ [ :field, chain.first ], [ :ellipsis, nil ], *chain.last(max - 1).map { [ :field, _1 ] } ]
        else
          [ [ :ellipsis, nil ], *chain.last(max).map { [ :field, _1 ] } ]
        end
      end
    end
  end
end
