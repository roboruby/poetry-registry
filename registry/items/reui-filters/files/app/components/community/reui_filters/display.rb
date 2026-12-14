# frozen_string_literal: true

module Community
  module ReuiFilters
    # How a rule reads: its path, its operator and its value, drawn for a
    # chip or a builder row and spelled out for the accessible name. The
    # controller draws the same way after a change. A field's display:
    # picks the value's look (:stack overlaps the options' icons with a
    # count, :labels prints the first labels and "+N", :pattern frames a
    # text with ellipses by its operator); unit: prints numbers grouped
    # with the unit before them; value_labels: names stored values
    # ({ true => "on" }).
    #
    # Adapted from ReUI's filters chip (MIT, Copyright (c) 2025 Keenthemes
    # Inc), https://github.com/keenthemes/reui.
    module Display
      private

      def values_of(value)
        return [] if value.nil? || value == ""

        value.is_a?(Array) ? value : [ value ]
      end

      def option_for(field, value)
        Array(field["options"]).find { _1["value"].to_s == value.to_s }
      end

      def option_label(field, value) = option_for(field, value)&.fetch("label", nil) || value.to_s

      def value_empty?(value) = values_of(value).empty?

      # A number in the field's unit: "$25,000".
      def unit_number(field, value)
        return "" if value.nil? || value == ""

        figure = Float(value, exception: false)
        return value.to_s unless figure

        number = figure == figure.to_i ? figure.to_i : figure
        "#{field["unit"]}#{helpers.number_with_delimiter(number)}"
      end

      # The value as words, for the accessible name and the default look.
      def value_text(field, operator, value)
        if value_empty?(value)
          return word(:select_placeholder) if Schema.option_backed?(field)

          return field["placeholder"] || word(:value_placeholder)
        end
        words = field["value_labels"]&.transform_keys(&:to_s)
        return words[value.to_s] if words&.key?(value.to_s)

        if Schema.arity(operator) == "range"
          from, to = values_of(value)
          return word(:value_range, from: shown_number(field, from), to: shown_number(field, to))
        end
        if value.is_a?(Array)
          return option_label(field, value.first) if value.size == 1

          return word(:value_count, count: value.size)
        end
        return word(value ? :true : :false) if value == true || value == false

        field["unit"].present? ? unit_number(field, value) : option_label(field, value)
      end

      def shown_number(field, value) = field["unit"].present? ? unit_number(field, value) : value.to_s

      # The value as drawn: the field's display, else the option's icon
      # and the words.
      def value_markup(field, operator, value)
        display = field["display"]&.to_s
        empty_text = field["empty_text"]
        return stack_markup(field, value) if display == "stack"
        return labels_markup(field, value) if display == "labels"
        return pattern_markup(field, operator, value) if display == "pattern"
        return String(empty_text) if empty_text && value_empty?(value)

        text = value_text(field, operator, value)
        single = values_of(value).one? ? values_of(value).first : nil
        icon = single && option_icon(option_for(field, single))
        return String(text) unless icon

        element_tag(:span, safe_join([ icon, text ]), **element_attributes(:display))
      end

      def stack_markup(field, value)
        picked = values_of(value).filter_map { option_for(field, _1) }
        return String(field["empty_text"] || word(:select_placeholder)) if picked.empty?
        if picked.one?
          return element_tag(:span, safe_join([ option_icon(picked.first), picked.first["label"] ].compact),
                             **element_attributes(:display))
        end

        max = (field["stack_max"] || 4).to_i
        icons = picked.first(max).map do |option|
          element_tag(:span, option_icon(option) || "", class: classnames("flex first:ms-0", field["stack_class"]))
        end
        overflow = field["stack_count"].to_s == "overflow"
        count = overflow ? picked.size - max : picked.size
        parts = [ element_tag(:span, safe_join(icons), **element_attributes(:stack)) ]
        parts << element_tag(:span, overflow ? "+#{count}" : count.to_s, **element_attributes(:count)) if count.positive?
        element_tag(:span, safe_join(parts), **element_attributes(:display))
      end

      def labels_markup(field, value)
        picked = values_of(value)
        return String(field["empty_text"] || word(:select_placeholder)) if picked.empty?

        max = (field["labels_max"] || 1).to_i
        parts = [ element_tag(:span, picked.first(max).map { option_label(field, _1) }.join(", "), class: "truncate") ]
        if picked.size > max
          parts << element_tag(:span, "+#{picked.size - max}", **element_attributes(:count, { "class" => "shrink-0" }))
        end
        element_tag(:span, safe_join(parts), **element_attributes(:display))
      end

      def pattern_markup(field, operator, value)
        term = value.to_s.strip
        return String(field["empty_text"] || field["placeholder"] || word(:value_placeholder)) if term.empty?

        loose = %w[contains not_contains].include?(operator&.fetch("value", nil))
        lead = loose || operator&.fetch("value", nil) == "ends_with"
        trail = loose || operator&.fetch("value", nil) == "starts_with"
        dots = -> { element_tag(:span, "...", **element_attributes(:ellipsis)) }
        parts = [ (dots.call if lead), element_tag(:span, term, class: "truncate"), (dots.call if trail) ].compact
        element_tag(:span, safe_join(parts), **element_attributes(:display, { "class" => "gap-0" }))
      end

      # A path as drawn: the fields' labels with a chevron between, shortened
      # by path_collapse:, the elided run an ellipsis titled with the path.
      def path_markup(rule_path)
        chain = Schema.chain(field_index, rule_path)
        return String(rule_path.join(word(:path_separator))) if chain.empty?

        segments = Schema.collapse(chain, path_collapse, max_path_segments)
        parts = segments.each_with_index.flat_map do |(kind, field), at|
          piece = if kind == :field then element_tag(:span, field["label"])
          else
                    element_tag(:span, "...", **element_attributes(:ellipsis, { "aria-hidden" => "true",
                                                                                "title" => path_text(rule_path) }))
          end
          at.zero? ? [ piece ] : [ separator_icon, piece ]
        end
        element_tag(:span, safe_join(parts), **element_attributes(:path))
      end

      def path_text(rule_path)
        chain = Schema.chain(field_index, rule_path)
        chain.empty? ? rule_path.join(word(:path_separator)) : chain.map { _1["label"] }.join(word(:path_separator))
      end

      def separator_icon
        @separator_icon ||= render(Poetry::Ui::Icon::Component.new(name: :"chevron-right", class: css(:separator)))
      end

      def operator_label(operator, rule)
        return word(:select_condition) unless operator

        rule["negated"] ? word(:negated, operator: operator["label"]) : operator["label"]
      end
    end
  end
end
