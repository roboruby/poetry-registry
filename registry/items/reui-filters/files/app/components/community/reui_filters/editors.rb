# frozen_string_literal: true

module Community
  module ReuiFilters
    # The value editors, each a template the controller clones into the
    # popover of the value it edits: a text or number box with Apply and
    # Discard fused on, two boxes for a range, the option menu (one or
    # several picks), True or False, the condition menu, and the editors a
    # field names with editor: (:toggles, :radios, :checks, :switch,
    # :native_select).
    #
    # Adapted from ReUI's filters editors (MIT, Copyright (c) 2025
    # Keenthemes Inc), https://github.com/keenthemes/reui.
    module Editors
      private

      def editor_templates
        schema_json
        list = [
          template_tag("editor:text", single_box_editor("text")),
          template_tag("editor:number", single_box_editor("number")),
          template_tag("editor:range", range_editor),
          template_tag("editor:boolean", editor_shell("boolean", :editor_boolean,
                                                      option_menu("#{stem}-bl-#{Schema::TOKEN}", boolean_rows, kind: "boolean")))
        ]
        operator_sets.each do |key, rows|
          menu = option_menu("#{stem}-os-#{Schema::TOKEN}", rows.map { _1.slice(:value, :label) },
                             kind: "operators", placeholder: word(:search_operators))
          list << template_tag("operators:#{key}", editor_shell("operators", :editor_operators, menu))
        end
        option_rows.each do |key, rows|
          option_modes[key].each do |mode|
            menu = option_menu("#{stem}-ol-#{Schema::TOKEN}", rows, kind: "options", multiple: mode == "many")
            list << template_tag("options:#{key}:#{mode}", editor_shell("options", :editor_list, menu))
          end
        end
        Schema.each_field(fields_tree) do |field|
          next unless field["editor"]

          list << template_tag("custom:#{Schema.key(field["path"])}", custom_editor(field))
        end
        list
      end

      def boolean_rows = [ { value: "true", label: word(:true) }, { value: "false", label: word(:false) } ]

      def editor_shell(kind, width, inner)
        element_tag(:div, inner, **element_attributes(:editor, { "class" => css(width), "data-reui-filters-editor" => kind }))
      end

      def button(variant:, size:, action:, label: nil, **options, &block)
        render(Poetry::Ui::Button::Component.new(variant: variant, size: size, label: label, type: :button,
                                                 "data-reui-filters-do" => action, **options), &block)
      end

      # A text or number box with Apply and Discard fused on its end.
      def single_box_editor(kind)
        input = render(Poetry::Ui::Input::Component.new(type: kind == "number" ? "number" : "text",
                                                        aria: { label: word(:filters_label) },
                                                        "data-reui-filters-input" => "value", autofocus: true,
                                                        step: (kind == "number" ? "any" : nil)))
        group = render(Poetry::Ui::ButtonGroup::Component.new(class: css(:editor_group))) do
          safe_join([
                      input,
                      button(variant: :outline, size: :icon, action: "commit", label: word(:apply)) { icon(:check) },
                      button(variant: :outline, size: :icon, action: "cancel", label: word(:discard)) { icon(:x) }
                    ])
        end
        editor_shell(kind, kind == "number" ? :editor_number : :editor_text, group)
      end

      # Two number boxes with the word between, Discard and Apply under them.
      def range_editor
        box = lambda do |bound|
          render(Poetry::Ui::Input::Component.new(type: "number", step: "any", aria: { label: word(:filters_label) }, class: "min-w-0 flex-1",
                                                  "data-reui-filters-input" => bound, autofocus: bound == "from"))
        end
        boxes = element_tag(:div, safe_join([ box.call("from"),
                                              element_tag(:span, word(:range_separator), **element_attributes(:range_word)),
                                              box.call("to") ]), **element_attributes(:range))
        footer = element_tag(:div, safe_join([
                                               button(variant: :ghost, size: button_size, action: "cancel") { word(:discard) },
                                               button(variant: :default, size: button_size, action: "commit") { word(:apply) }
                                             ]), **element_attributes(:editor_footer))
        editor_shell("range", :editor_text, safe_join([ boxes, footer ]))
      end

      def custom_editor(field)
        kind = field["editor"].to_s
        options = Array(field["options"])
        inner = case kind
        when "toggles" then toggles_editor(field, options)
        when "radios" then radios_editor(field, options)
        when "checks" then checks_editor(field, options)
        when "switch" then switch_editor(field)
        when "native_select" then native_select_editor(field, options)
        else raise ArgumentError, "reui_filters: editor: takes toggles, radios, checks, switch or native_select, not #{kind}"
        end
        element_tag(:div, inner, "data-slot" => "reui-filters-editor", "data-reui-filters-editor" => "custom:#{kind}",
                                 class: field["class_name"])
      end

      # A segmented control: each press commits, the popover stays.
      def toggles_editor(field, options)
        group = render(Poetry::Ui::ToggleGroup::Component.new(type: :multiple, variant: :outline, spacing: 0,
                                                              label: field["label"], values: [])) do |toggles|
          options.each { |option| toggles.with_item(value: option["value"].to_s) { option["label"] } }
          ""
        end
        element_tag(:div, group, class: "p-2")
      end

      # One choice, each a radio with its hint: choosing commits and closes.
      def radios_editor(field, options)
        group = render(Poetry::Ui::RadioGroup::Component.new(name: "#{stem}-#{field["id"]}-#{Schema::TOKEN}-radio", label: field["label"],
                                                             class: "flex w-56 flex-col gap-0 p-1")) do |radios|
          options.each do |option|
            radios.with_item(value: option["value"].to_s, label: option["label"], description: option["description"],
                             variant: :card, id: "#{stem}-#{field["id"]}-#{Schema::TOKEN}-#{option["value"]}")
          end
          ""
        end
        group
      end

      # Checkboxes for a short closed set, each tick a commit, the count and
      # Clear under them.
      def checks_editor(field, options)
        rows = options.map do |option|
          box_id = "#{stem}-#{field["id"]}-#{Schema::TOKEN}-#{option["value"]}"
          element_tag(:label, safe_join([
                                          render(Poetry::Ui::Checkbox::Component.new(id: box_id, checked: false,
                                                                                     "data-reui-filters-check" => option["value"].to_s)),
                                          element_tag(:span, option["label"], class: "text-sm")
                                        ]), **element_attributes(:choice_row, { "for" => box_id }))
        end
        footer = element_tag(:div, safe_join([
                                               element_tag(:span, "", **element_attributes(:count, { "data-reui-filters-tally" => "" })),
                                               button(variant: :ghost, size: :sm, action: "clear-picks") { word(:clear) }
                                             ]), **element_attributes(:choice_footer))
        element_tag(:div, safe_join(rows + [ footer ]), class: "flex w-56 flex-col p-1")
      end

      # A switch, for a value that is the control's own state.
      def switch_editor(field)
        element_tag(:label, safe_join([
                                        element_tag(:span, field["label"], class: "text-sm"),
                                        render(Poetry::Ui::Switch::Component.new(checked: false, label: field["label"]))
                                      ]), class: "flex w-40 cursor-pointer items-center justify-between gap-3 p-2 font-normal")
      end

      # The platform's own menu, its empty option clearing the filter.
      def native_select_editor(field, options)
        choices = [ [ field["empty_text"] || word(:select_placeholder), "" ] ] + options.map { [ _1["label"], _1["value"].to_s ] }
        select = render(Poetry::Ui::NativeSelect::Component.new(label: field["label"], options: choices, class: "w-full",
                                                                "data-reui-filters-select" => ""))
        element_tag(:div, select, class: "w-48 p-2")
      end
    end
  end
end
