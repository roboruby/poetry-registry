# frozen_string_literal: true

module Community
  module ReuiAutocomplete
    # A text input that suggests as you type. Its text is the value: free
    # text submits under name: as typed, and a picked suggestion writes its
    # value into the input and closes the list. The suggestions are rendered
    # on the server, from items: or from the block, and filtered in the
    # browser by Poetry's autocomplete controller: the list opens on the
    # first key, the arrows move the highlight, Enter or a click picks,
    # Escape closes and keeps focus in the input.
    #
    # The block yields the autocomplete, whose item and group methods render
    # where they are written, so a row may hold any markup (an avatar, two
    # lines) and rows may sit under group labels. A row matches on its value
    # and on its keywords:, and a group none of whose rows match hides.
    #
    # size: is the input's height (28, 32 or 36 pixels). auto_highlight:
    # highlights the first match while filtering, so Enter picks it.
    # show_clear: adds a button at the input's end that empties it while it
    # holds text; show_trigger: a chevron button there that opens and closes
    # the list, hidden while the clear button shows. disabled: dims the
    # input, which can then neither be typed into nor opened. status: adds
    # a polite status line over the list that counts the matches or says
    # none matched. url: loads the rows from the host instead: the
    # controller asks the url for the typed text after a 300ms pause and
    # shows the rows the response's own reui_autocomplete renders, with the
    # status line's loading text meanwhile.
    #
    # Adapted from ReUI's autocomplete (MIT, Copyright (c) 2025 Keenthemes
    # Inc), https://github.com/keenthemes/reui. The original's parts are one
    # component with options; its Collection and Row are the item and group
    # methods, and its onValueChange is the input's own input event.
    #
    # @example Free text with suggestions
    #   <%= reui_autocomplete(name: "tag", label: "Tag", placeholder: "Search items",
    #                         items: [ "Feature", "Fix", "Bug", "Docs" ]) %>
    # @example A small field with its clear and trigger buttons, the first match highlighted
    #   <%= reui_autocomplete(name: "tag", label: "Tag", size: :sm, show_clear: true, show_trigger: true,
    #                         auto_highlight: true, items: [ "feature", "fix", "bug" ]) %>
    # @example People under group labels, matched on their team and role too
    #   <%= reui_autocomplete(name: "assignee", label: "Assignee", placeholder: "e.g. John, Developer") do |autocomplete| %>
    #     <%= autocomplete.group("Design Team") do %>
    #       <%= autocomplete.item("Emma Davis", keywords: [ "Design Team", "UI Designer" ], class: "gap-2.5") do %>
    #         <%= poetry_avatar(class: "size-9") { "ED" } %>
    #         <span class="truncate font-medium">Emma Davis</span>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    # @example Rows from the host, with a status line
    #   <%= reui_autocomplete(name: "developer", label: "Developer", url: "/developers/search", show_clear: true,
    #                         status: { loading: "Searching developers...",
    #                                   found: { one: "%{count} developer found", other: "%{count} developers found" } }) %>
    class Component < Poetry::Core::Component
      helper :reui_autocomplete

      IDENTIFIER = :"community--reui-autocomplete"

      # The input's heights: 28, 32 and 36 pixels.
      SIZES = %i[sm default lg].freeze

      # The aria attributes a caller (or a Field's control_attributes) passes
      # name the input, not the root.
      INPUT_ARIA = /\Aaria-/

      # The original's English, the default of each lookup.
      ENGLISH = {
        empty: "No items found.",
        loading: "Searching...",
        found_one: "%{count} result",
        found_other: "%{count} results",
        none: "No results for \"%{query}\"",
        error: "Something went wrong. Please try again.",
        clear: "Clear",
        toggle: "Show suggestions"
      }.freeze

      AGENT_RULES = [
        "The input IS the value: name: is the param key, free text submits as typed, and a picked row writes its " \
        "value into the input. Listen for the input's own input event, or poetry:autocomplete:commit for a pick.",
        "Rows come from items: (strings, { value:, label:, keywords:, disabled: } hashes, or { group:, items: [...] } " \
        "hashes) or from the block: autocomplete.item(value, keywords:) { markup } and autocomplete.group(label) { rows }.",
        "Give the input a name: label: when no visible label names it, or id: and a poetry_label(for_id:).",
        "url: loads the rows from the host for the typed text (param: names the parameter); its response renders " \
        "reui_autocomplete with the matching rows. Pair it with status: for the loading and count line."
      ].freeze

      use_stimulus do
        on :root, unless: :disabled do
          controller :autocomplete do
            register
            value :open_on_focus, "false"
          end
          behavior :popper, side: "bottom", align: "start", side_offset: 4
          controller IDENTIFIER do
            register
            value :auto_highlight
            value :url, if: :remote?
            value :param, if: :remote?
            value :idle_text, from: :idle_text, if: :status_line?
            value :found_one_text, from: :found_one_text, if: :status_line?
            value :found_other_text, from: :found_other_text, if: :status_line?
            value :none_text, from: :none_text, if: :status_line?
            value :error_text, from: :error_text, if: :status_line?
            action :typed, on: :input
            action :opened, on: "poetry:autocomplete:open"
            action :closed, on: "poetry:autocomplete:closed"
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :input, unless: :disabled do
          controller :autocomplete do
            target :input
            action :input, on: :input
            action :focus, on: :focus
            action :blurred, on: :focusout
            action :keydown, on: :keydown
          end
          controller(:popper) { target :anchor }
          controller(IDENTIFIER) { target :input }
        end
        on :trigger, unless: :disabled do
          controller IDENTIFIER do
            target :trigger
            action :hold, on: :mousedown
            action :toggle, on: :click
          end
        end
        on :clear, unless: :disabled do
          controller IDENTIFIER do
            target :clear
            action :hold, on: :mousedown
            action :clear, on: :click
          end
        end
        on :content, unless: :disabled do
          controller(:autocomplete) { target :content }
          controller(:popper) { target :content }
          controller(IDENTIFIER) { target :content }
        end
        on :status, unless: :disabled do
          controller(IDENTIFIER) { target :status }
        end
        on :loading, unless: :disabled do
          controller(IDENTIFIER) { target :loading }
        end
        on :empty, unless: :disabled do
          controller(:autocomplete) { target :empty }
          controller(IDENTIFIER) { target :empty }
        end
        on :list, unless: :disabled do
          controller(:autocomplete) { target :list }
          controller(IDENTIFIER) { target :list }
        end
        on :item, unless: :disabled do
          controller :autocomplete do
            action :item_press, on: :pointerdown
            action :item_enter, on: :pointerenter
          end
        end
      end

      option :id, :string, doc: "The input's DOM id (a label's for= target); the root's, list's and rows' ids derive " \
                                "from it (-root, -list, -item-n)."
      option :name, :string, doc: "The form param the input's text submits under, as typed or as picked."
      option :value, :string, doc: "The input's starting text."
      option :placeholder, :string, doc: "Placeholder text shown while the input is empty."
      option :label, :string, doc: "The input's accessible name, when no visible label names it."
      option :size, :symbol, default: :default, doc: "The input's height: sm 28px, default 32px, lg 36px."
      option :items, ActiveModel::Type::Value.new, default: [].freeze,
                     doc: "The rows: strings, { value:, label:, keywords:, disabled: } hashes, or { group:, items: [...] } " \
                          "hashes for rows under a group label. Rows from the block follow them."
      option :empty_text, :string, doc: "What the list says when nothing matches (\"No items found.\"); a status line " \
                                        "says it instead when status: is on."
      option :auto_highlight, :boolean, default: false, doc: "Highlights the first match while filtering, so Enter picks it."
      option :show_clear, :boolean, default: false, doc: "A button at the input's end that empties it, shown while it holds text."
      option :show_trigger, :boolean, default: false,
                            doc: "A chevron button at the input's end that opens and closes the list; the clear " \
                                 "button takes its place while the input holds text."
      option :disabled, :boolean, default: false, doc: "Dims the input, which can be neither typed into nor opened."
      option :status, ActiveModel::Type::Value.new, default: false,
                      doc: "A polite status line over the list: true for the English texts, or a Hash of idle: (shown " \
                           "while the input is empty), loading:, found: (a String or { one:, other: } with %{count}), " \
                           "none: (with %{query}) and error:."
      option :url, :string, doc: "Where the rows come from for the typed text: the response renders reui_autocomplete " \
                                 "with the matching rows, and they replace the list's."
      option :param, :string, default: "q", doc: "The query parameter url: receives the typed text in."
      option :content_class, :string, doc: "Classes for the popup, merged after its own (\"pt-0\")."
      option :list_class, :string, doc: "Classes for the scrolling list, merged after its own."

      validates :size, inclusion: { in: SIZES }

      part "reui-autocomplete", "The field: the input with its buttons, and the popup it anchors",
           states: { "data-size" => { condition: "always - size:", values: SIZES.map(&:to_s) },
                     "data-disabled" => "disabled: is set" }
      part "reui-autocomplete-input", "The text input, role=combobox: the value itself",
           states: { "data-size" => { condition: "always - size:", values: SIZES.map(&:to_s) } }
      part "reui-autocomplete-trigger", "show_trigger: the chevron button that opens and closes the list, hidden " \
                                        "while the clear button shows"
      part "reui-autocomplete-clear", "show_clear: the button that empties the input, hidden while it is empty"
      part "reui-autocomplete-content", "The popup, placed under the input by Poetry's popper",
           states: { "data-open" => "the list is open", "data-closed" => "the list is closed",
                     "data-empty" => "no row matches" }
      part "reui-autocomplete-status", "status: the polite status line over the list"
      part "reui-autocomplete-loading", "With status:, the loading view the status line shows while url: rows load"
      part "reui-autocomplete-status-loading", "The loading view: a spinner and the loading text"
      part "reui-autocomplete-empty", "The no-matches message, hidden while anything matches"
      part "reui-autocomplete-list", "The listbox, which scrolls"
      part "reui-autocomplete-group", "autocomplete.group: rows under a label, hidden while none of them match"
      part "reui-autocomplete-group-label", "A group's label"
      part "autocomplete-item", "One row, role=option: Poetry's autocomplete finds its rows by this slot",
           states: { "data-value" => "always - what a pick writes into the input",
                     "data-label" => "always - the value and the keywords, which the typed text matches",
                     "data-highlighted" => "the keyboard or pointer highlight",
                     "data-disabled" => "disabled: - never highlighted or picked" }

      # The rows, rendered before the template reads them so the popup
      # knows whether it holds any.
      # @api private
      def before_render
        list_markup
      end

      # One row: role=option, its value written into the input when picked.
      #
      # @param value [String] what a pick writes into the input, and the text shown without a block
      # @param keywords [Array<String>] more words the typed text matches
      # @param disabled [Boolean] never highlighted or picked
      # @param attributes [Hash] the row's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the row
      def item(value, keywords: [], disabled: false, **attributes, &block)
        value = value.to_s
        inner = block ? helpers.capture(&block) : value
        row_tag(value, inner, keywords:, disabled:, attributes:)
      end

      # Rows under a label: a group, hidden while none of its rows match.
      #
      # @param label [String] the group's label
      # @param label_class [String, nil] classes for the label, merged after its own
      # @param attributes [Hash] the group's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the group
      def group(label, label_class: nil, **attributes, &block)
        raise ArgumentError, "reui_autocomplete: autocomplete.group cannot sit inside another group" if @in_group

        @in_group = true
        group_tag(label, block ? helpers.capture(&block) : "", label_class:, attributes:)
      ensure
        @in_group = false
      end

      # The root: its id, size and disabled state.
      def root_attributes
        attrs = { "id" => "#{input_id}-root", "data-size" => size.to_s }
        attrs["data-disabled"] = "" if disabled
        super(attrs)
      end

      # The input's id: the given id, else a stable instance id.
      # @api private
      def input_id
        @input_id ||= id.presence || poetry_instance_id("reui-autocomplete")
      end

      # The listbox's id.
      # @api private
      def list_id = "#{input_id}-list"

      # The rows' markup: items: first, then the block's.
      # @api private
      def list_markup
        @list_markup ||= safe_join([ *Array(items).map { |entry| entry_tag(entry) }, content.to_s ])
      end

      # The text input's attributes.
      # @api private
      def input_attributes
        attrs = {
          "type" => "text", "id" => input_id, "name" => name, "value" => value, "placeholder" => placeholder,
          "autocomplete" => "off", "spellcheck" => "false", "role" => "combobox", "aria-autocomplete" => "list",
          "aria-haspopup" => "listbox", "aria-expanded" => "false", "aria-controls" => list_id,
          "data-size" => size.to_s,
          "class" => classnames(Poetry::Ui::Input::Style.css, css(:input), css(:"input_#{size}"))
        }
        attrs["aria-label"] = label if label.present?
        attrs["disabled"] = true if disabled
        element_attributes(:input, attrs.merge(@input_aria).compact)
      end

      # The chevron button's attributes.
      # @api private
      def trigger_attributes
        attrs = { "type" => "button", "tabindex" => "-1", "aria-label" => say(:toggle), "aria-haspopup" => "listbox",
                  "aria-expanded" => "false", "aria-controls" => list_id }
        attrs["disabled"] = true if disabled
        element_attributes(:trigger, attrs)
      end

      # The clear button's attributes: hidden while the input is empty.
      # @api private
      def clear_attributes
        attrs = { "type" => "button", "tabindex" => "-1", "aria-label" => say(:clear) }
        attrs["hidden"] = true if value.blank?
        attrs["disabled"] = true if disabled
        element_attributes(:clear, attrs)
      end

      # The popup's attributes: closed, and empty when it holds no row.
      # @api private
      def content_attributes
        attrs = { "class" => classnames(css(:content), content_class), "data-closed" => "", "hidden" => true }
        attrs["data-empty"] = "" if list_markup.blank?
        element_attributes(:content, attrs)
      end

      # The status line's attributes.
      # @api private
      def status_attributes
        element_attributes(:status, { "role" => "status", "aria-live" => "polite", "aria-atomic" => "true" })
      end

      # The no-matches message's attributes.
      # @api private
      def empty_attributes
        element_attributes(:empty, { "role" => "status", "aria-live" => "polite", "hidden" => true })
      end

      # The listbox's attributes, named as the input is: the caller's
      # aria-labelledby, else label:. An input named by a label[for] leaves
      # it to Poetry's controller, which points the listbox at that label.
      # @api private
      def list_attributes
        attrs = { "role" => "listbox", "id" => list_id, "class" => classnames(css(:list), list_class) }
        if @input_aria["aria-labelledby"].present?
          attrs["aria-labelledby"] = @input_aria["aria-labelledby"]
        elsif (name = label.presence || @input_aria["aria-label"]).present?
          attrs["aria-label"] = name
        end
        element_attributes(:list, attrs)
      end

      # The loading view the status line shows while rows load.
      # @api private
      def loading_view
        spinner = render(Poetry::Ui::Icon::Component.new(name: :"loader-circle", class: css(:spinner)))
        element_tag(:div, safe_join([ spinner, status_texts[:loading] ]), **element_attributes(:status_loading))
      end

      # Whether the status line renders.
      # @api private
      def status_line? = status.present? && status != false

      # Whether rows load from the host.
      # @api private
      def remote? = url.present?

      # The no-matches message.
      # @api private
      def empty_message = empty_text.presence || say(:empty)

      # The status line's text while the input is empty.
      # @api private
      def idle_text = status_texts[:idle]

      # The count of one match, with %{count}.
      # @api private
      def found_one_text = status_texts[:found_one]

      # The count of several matches, with %{count}.
      # @api private
      def found_other_text = status_texts[:found_other]

      # What the status line says when nothing matches, with %{query}.
      # @api private
      def none_text = status_texts[:none]

      # What the status line says when the rows could not load.
      # @api private
      def error_text = status_texts[:error]

      private

      # Pulls the aria-* attributes (flat, or nested aria: {}) off the root
      # for the input, so a Field's control_attributes name the real control.
      def initialize(**)
        super
        @input_aria = @html_attributes.keys.grep(INPUT_ARIA).to_h { |key| [ key.to_s, @html_attributes.delete(key) ] }
        nested = @html_attributes.delete("aria")
        @input_aria.merge!(nested.to_h { |key, given| [ "aria-#{key}", given ] }) if nested.is_a?(Hash)
      end

      # status:, as the texts the status line uses.
      def status_texts
        @status_texts ||= begin
          given = case status
          when Hash then status.to_h.symbolize_keys
          when String then { idle: status }
          else {}
          end
          found = given[:found]
          found = { one: found, other: found } if found.is_a?(String)
          found = (found || {}).to_h.symbolize_keys
          { idle: given[:idle].to_s, loading: given[:loading] || say(:loading),
            found_one: found[:one] || say(:found_one), found_other: found[:other] || say(:found_other),
            none: given[:none] || say(:none), error: given[:error] || say(:error) }
        end
      end

      # One entry of items:, as a row or a group.
      def entry_tag(entry)
        return row_tag(entry.to_s, entry.to_s) unless entry.is_a?(Hash)

        entry = entry.to_h.symbolize_keys
        if entry.key?(:group)
          rows = safe_join(Array(entry[:items]).map { |inner| entry_tag(inner) })
          return group_tag(entry[:group].to_s, rows)
        end

        value = entry.fetch(:value).to_s
        label = entry[:label].presence&.to_s || value
        row_tag(value, label, keywords: [ (label unless label == value), *Array(entry[:keywords]) ].compact,
                              disabled: entry[:disabled] ? true : false)
      end

      def row_tag(value, inner, keywords: [], disabled: false, attributes: {})
        own = { "data-slot" => "autocomplete-item", "id" => "#{input_id}-item-#{next_index(:item)}", "role" => "option",
                "data-value" => value, "data-label" => [ value, *Array(keywords).map(&:to_s) ].join("\n") }
        own.merge!("data-disabled" => "", "aria-disabled" => "true") if disabled
        element_tag(:div, inner, **part_attributes(:item, own, attributes))
      end

      def group_tag(label, rows, label_class: nil, attributes: {})
        label_id = "#{input_id}-group-#{next_index(:group)}"
        heading = element_tag(:div, label, **part_attributes(:group_label, { "id" => label_id }, { class: label_class }))
        own = { "role" => "group", "aria-labelledby" => label_id }
        element_tag(:div, safe_join([ heading, rows ]), **part_attributes(:group, own, attributes))
      end

      def next_index(kind)
        @indexes ||= Hash.new(-1)
        @indexes[kind] += 1
      end

      # A part's attributes: its slot and classes, the caller's classes
      # merged after its own, its own markup, then the caller's other
      # attributes.
      def part_attributes(part, own, attributes)
        attributes = attributes.transform_keys(&:to_s)
        given = attributes.delete("class")
        element_attributes(part, { "class" => classnames(css(part), given) }.merge(own).merge(attributes))
      end

      def say(key)
        t("community.reui_autocomplete.#{key}", default: ENGLISH.fetch(key))
      end
    end
  end
end
