# frozen_string_literal: true

module Community
  module ReuiEmojiPicker
    # An emoji picker: a search, a bar of category tabs, a grid of emoji by
    # category under sticky category names, and a footer with a preview of
    # the highlighted emoji and a skin tone menu. It opens from a trigger
    # in Poetry's popover, or sits inline in its panel. With no block,
    # reui_emoji_picker renders a trigger and its popover with every part.
    # The block yields the picker and its parts, each rendered where it is
    # written, so they can be arranged freely: picker.trigger and
    # picker.popup (written together: the trigger renders with the popup),
    # or picker.panel inline; inside either, picker.header,
    # picker.search, picker.categories, picker.list, picker.footer,
    # picker.preview and picker.skin_tone, each in the order written (with
    # no block a popup or a panel holds all of them). picker.emoji draws a
    # value anywhere in the picker the way the grid draws it.
    #
    # The emoji, their names, keywords and category names come from
    # emojibase's data (MIT), which the controller fetches in the browser
    # from data_url: once per page and shares between pickers; the server
    # renders skeleton rows in their place. A strict content security
    # policy allows that address in connect-src, or a host serves a copy
    # of the emojibase-data package and points data_url: at it. Emoji
    # newer than the device can draw are hidden (emoji_version: "auto").
    #
    # Search ranks names, shortcodes and keywords as the person types.
    # The arrows move through the grid from the search (the search keeps
    # focus; the grid is its listbox), Enter picks, Shift+Enter picks and
    # keeps the popover open, and typing in the grid goes on in the search.
    # Escape closes the popover and focus returns to the trigger (or to
    # insert_into:'s field). A pick sets value:, stores the emoji in the
    # recent list (localStorage under recent_storage_key:) and dispatches
    # community--reui-emoji-picker:change with { value, emoji, skinTone }.
    # The skin tone (0 to 5) applies to every emoji that takes one and is
    # stored under skin_tone_storage_key:.
    #
    # Adapted from ReUI's emoji-picker (MIT, Copyright (c) 2025 Keenthemes
    # Inc), https://github.com/keenthemes/reui. The React parts are the
    # yielded picker's methods: EmojiPickerContent is popup (content is the
    # block), EmojiPickerSkinTone is skin_tone and EmojiPickerValue is
    # emoji. onEmojiSelect and onValueChange are the change event, and a
    # picker the host keeps at a value of its own (the original's value=
    # with onValueChange) is controlled: true.
    #
    # @example A popover picker that inserts into a message field
    #   <%= poetry_input_group do %>
    #     <%= poetry_input_group_input(id: "message", placeholder: "Message") %>
    #     <%= poetry_input_group_addon(align: :"inline-end") do %>
    #       <%= reui_emoji_picker(controlled: true, insert_into: "message") do |picker| %>
    #         <%= picker.trigger(variant: :ghost, size: :"icon-sm") %>
    #         <%= picker.popup(side: :top, align: :end) %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    # @example An inline picker that submits its value in a form
    #   <%= poetry_card(class: "w-fit py-0") do %>
    #     <%= reui_emoji_picker(value: @status.emoji, name: "status[emoji]") { |picker| picker.panel } %>
    #   <% end %>
    # @example Parts arranged: a page's own row above the search
    #   <%= reui_emoji_picker(id: "page-icon", value: "🎯", label: "Page icon") do |picker| %>
    #     <%= picker.trigger(variant: :ghost) %>
    #     <%= picker.popup do %>
    #       <%= poetry_button(variant: :ghost, size: :sm, command: "--clear", commandfor: "page-icon") { "Remove" } %>
    #       <%= picker.header { picker.search } %>
    #       <%= picker.categories %>
    #       <%= picker.list %>
    #       <%= picker.footer { safe_join([ picker.preview, picker.skin_tone ]) } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :reui_emoji_picker

      IDENTIFIER = :"community--reui-emoji-picker"
      # The pinned emojibase-data release the controller fetches.
      DATA_URL = "https://cdn.jsdelivr.net/npm/emojibase-data@17.0.0"
      # The Unicode categories, in their standard order.
      CATEGORIES = %w[smileys people nature food travel activities objects symbols flags].freeze
      SIZES = %i[sm default lg].freeze
      RECENT_MODES = %i[frequent recent].freeze
      SHORTCODE_PRESETS = %w[github iamcal emojibase cldr].freeze
      # Cells per row the stylesheet lays out; :auto fills the panel.
      COLUMNS = (4..12).freeze
      # Each tab's Lucide icon, by section.
      CATEGORY_ICONS = {
        "recent" => :clock, "smileys" => :"face-slightly-smiling", "people" => :"user-round", "nature" => :leaf, "food" => :coffee,
        "travel" => :car, "activities" => :volleyball, "objects" => :lightbulb, "symbols" => :heart, "flags" => :flag,
        "custom" => :sparkles
      }.freeze
      HAND = "✋"
      TONE_MODIFIERS = [ "", "\u{1F3FB}", "\u{1F3FC}", "\u{1F3FD}", "\u{1F3FE}", "\u{1F3FF}" ].freeze
      # The words the picker says, in English; each is a translation key
      # under community.reui_emoji_picker.
      WORDS = {
        trigger: "Add emoji", panel: "Emoji picker", search: "Search emoji", clear_search: "Clear search",
        list: "Emoji", categories: "Emoji categories", frequent: "Frequently used", recent: "Recently used",
        search_results: "Search results", custom: "Custom", smileys: "Smileys & emotion", people: "People & body",
        nature: "Animals & nature", food: "Food & drink", travel: "Travel & places", activities: "Activities",
        objects: "Objects", symbols: "Symbols", flags: "Flags", skin_tone: "Skin tone", empty: "No emoji found",
        empty_hint: "Try another word or a shortcode", loading: "Loading emoji", error: "Couldn't load emoji",
        retry: "Try again", preview: "Pick an emoji", found_one: "1 emoji found", found_other: "%{count} emoji found",
        selected: "%{label} selected"
      }.freeze
      TONE_WORDS = %w[Default Light Medium-light Medium Medium-dark Dark].freeze

      AGENT_RULES = [
        "With no block reui_emoji_picker renders a trigger and its popover. With a block, write picker.trigger then " \
        "picker.popup together, or picker.panel inline; inside them picker.header { picker.search }, " \
        "picker.categories, picker.list and picker.footer { picker.preview + picker.skin_tone }.",
        "Listen for community--reui-emoji-picker:change (detail { value, emoji, skinTone }); value is the native " \
        "emoji in its tone, or :shortcode: for a custom emoji.",
        "A picker that inserts and keeps no value of its own is controlled: true (with insert_into: a field id to " \
        "insert at its caret); a form field gives name:.",
        "custom_emojis: [{ id:, label:, src:, shortcodes:, tags:, category: }] adds image emoji; custom_categories: " \
        "[{ id:, label:, icon: or src: }] gives their tab; sections: orders the sections (\"recent\", custom ids, " \
        "the nine category keys).",
        "Buttons command it: command: \"--select\" with value: an emoji picks it, \"--clear\" empties the value, " \
        "\"--random\" with value: category keys picks one at random; commandfor: the picker's id."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            value :value, from: :value_text
            value :controlled
            value :data_url
            value :locale
            value :shortcodes, from: :shortcode_presets
            value :emoji_version, from: :emoji_version_text
            value :categories, from: :category_order
            value :custom, from: :custom_list
            value :custom_categories, from: :custom_category_list
            value :recent_mode, from: :recent_mode_text
            value :recent_limit, from: :recent_limit_number
            value :recent, from: :recent_list
            value :recent_key, from: :recent_key_text
            value :skin_tone, from: :tone
            value :tone_key, from: :tone_key_text
            value :columns, from: :column_count
            value :close_on_select
            value :insert_into, from: :insert_into_text
            value :labels, from: :client_labels
            value :disabled
            action :command, on: :command
            action :opened, on: "poetry:popover:open"
            action :closed, on: "poetry:popover:closed"
            action :prefetch, on: %i[pointerover focusin]
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :value, :string, doc: "The picked emoji: a native emoji, or :shortcode: for a custom one."
      option :controlled, :boolean, default: false,
                                    doc: "A pick dispatches change and leaves the value to the host (the original's " \
                                         "value= with onValueChange); with no value: the trigger keeps its icon."
      option :name, :string, doc: "The form parameter a hidden input submits the value as."
      option :form, :string, doc: "The id of the form the hidden input belongs to, when outside it."
      option :required, :boolean, default: false, doc: "A form will not submit without a value."
      option :disabled, :boolean, default: false, doc: "Disables the trigger and the panel."
      option :invalid, :boolean, default: false, doc: "Marks the trigger aria-invalid."
      option :label, :string, doc: "Names the trigger, the popup and an inline panel (\"Add emoji\", \"Emoji picker\")."
      option :data_url, :string, default: DATA_URL, doc: "Base address of an emojibase-data copy (the pinned CDN release)."
      option :locale, :string, default: "en", doc: "An emojibase locale: names, keywords and category names in it."
      option :shortcodes, ActiveModel::Type::Value.new, default: [ "github" ],
                                                         doc: "Shortcode sets searched and shown (github, iamcal, " \
                                                              "emojibase, cldr); false fetches none."
      option :emoji_version, ActiveModel::Type::Value.new, default: "auto",
                                                            doc: "Hides emoji newer than this Emoji version; \"auto\" " \
                                                                 "hides what the device cannot draw."
      option :sections, ActiveModel::Type::Value.new, doc: "The sections in order: \"recent\", custom category ids " \
                                                               "and category keys. All by default."
      option :custom_emojis, ActiveModel::Type::Value.new, default: [],
                                                            doc: "Image emoji: [{ id:, label:, src:, shortcodes:, tags:, " \
                                                                 "category: }]."
      option :custom_categories, ActiveModel::Type::Value.new, default: [],
                                                                doc: "Tabs for custom emoji: [{ id:, label:, icon: (a " \
                                                                     "Lucide name) or src: (an image) }]."
      option :recent_mode, :symbol, default: :frequent, doc: "frequent orders recent emoji by use count, recent by last use."
      option :recent_limit, :integer, doc: "How many recent emoji show; two rows by default, 0 hides the section."
      option :recent, ActiveModel::Type::Value.new, default: [],
                                                    doc: "A recent list to start from: [{ id: hexcode, count: }]."
      option :recent_storage_key, ActiveModel::Type::Value.new, default: "reui-emoji-picker-recent",
                                                                 doc: "localStorage key of the recent list; nil keeps it " \
                                                                      "for the page only."
      option :default_skin_tone, :integer, default: 0, doc: "The skin tone before a person picks one: 0 (default) to 5 (dark)."
      option :skin_tone_storage_key, ActiveModel::Type::Value.new, default: "reui-emoji-picker-skin-tone",
                                                                    doc: "localStorage key of the skin tone; nil keeps " \
                                                                         "it for the page only."
      option :size, :symbol, default: :default, doc: "sm, default or lg: 16, 20 or 26px glyphs in 26, 30 or 38px cells."
      option :columns, ActiveModel::Type::Value.new, default: 8, doc: "Cells per row, 4 to 12, or :auto to fill the panel."
      option :close_on_select, :boolean, default: true, doc: "A pick closes the popover (Shift keeps it open)."
      option :insert_into, :string, doc: "The id of a text field each pick is inserted into at its caret; focus " \
                                         "returns to it when the popover closes."

      validates :size, inclusion: { in: SIZES }
      validates :recent_mode, inclusion: { in: RECENT_MODES }
      validates :default_skin_tone, inclusion: { in: 0..5 }
      validate :columns_known
      validate :shortcodes_known

      part "reui-emoji-picker", "The root, display: contents: the parts, the trigger and the hidden field"
      part "reui-emoji-picker-panel", "picker.panel, or the popup's surface: the parts in a column",
           states: { "data-surface" => { condition: "always", values: %w[inline popup] },
                     "data-size" => { condition: "always", values: SIZES.map(&:to_s) },
                     "data-columns" => "the cells per row, or auto",
                     "data-status" => { condition: "always", values: %w[loading ready error] },
                     "data-disabled" => "disabled: true" }
      part "reui-emoji-picker-header", "picker.header: the row above the grid"
      part "reui-emoji-picker-search", "picker.search: Poetry's input group, the grid's combobox"
      part "reui-emoji-picker-categories", "picker.categories: Poetry's tabs, one per section"
      part "reui-emoji-picker-list", "picker.list: the listbox of sections",
           states: { "data-keyboard" => "the keyboard moves the highlight",
                     "data-overflow-start" => "rows are scrolled out above",
                     "data-overflow-end" => "rows are scrolled out below" }
      part "reui-emoji-picker-loading", "The skeleton rows while the data loads"
      part "reui-emoji-picker-grid", "The sections the controller draws"
      part "reui-emoji-picker-empty", "The search's empty state"
      part "reui-emoji-picker-error", "The failed load, with Try again"
      part "reui-emoji-picker-status", "The live region announcing results and picks"
      part "reui-emoji-picker-section", "One section: its name and its cells"
      part "reui-emoji-picker-section-header", "A section's sticky name"
      part "reui-emoji-picker-rows", "A section's grid of cells"
      part "reui-emoji-picker-emoji", "One cell, a listbox option",
           states: { "data-active" => "highlighted", "data-keyboard" => "highlighted by the keyboard",
                     "data-selected" => "the value" }
      part "reui-emoji-picker-glyph", "An emoji drawn in the emoji font"
      part "reui-emoji-picker-image", "A custom emoji's image"
      part "reui-emoji-picker-footer", "picker.footer: the row under the grid"
      part "reui-emoji-picker-preview", "picker.preview: the highlighted emoji, its name and shortcode"
      part "reui-emoji-picker-preview-emoji", "The preview of an emoji"
      part "reui-emoji-picker-preview-label", "The emoji's name"
      part "reui-emoji-picker-preview-code", "The emoji's first shortcode"
      part "reui-emoji-picker-preview-empty", "The preview while nothing is highlighted"
      part "reui-emoji-picker-skin-tone", "picker.skin_tone: Poetry's dropdown menu of six tones"
      part "reui-emoji-picker-value", "picker.emoji: a value drawn like the grid draws it",
           states: { "data-placeholder" => "no value" }
      part "reui-emoji-picker-value-placeholder", "What picker.emoji shows while there is no value"
      part "reui-emoji-picker-field", "The hidden input that submits the value, with name:"

      # The picker: the block's parts (or a trigger and its popover), and
      # the hidden field.
      # @api private
      def call
        body = content? ? content.to_s : safe_join([ trigger, popup ])
        raise ArgumentError, "reui_emoji_picker: picker.trigger needs a picker.popup after it" if @trigger

        element_tag(:div, safe_join([ body, field ]), **root_attributes)
      end

      # The root: its id, which commands and the parts' ids derive from.
      def root_attributes
        super({ "id" => stem, "data-reui-emoji-picker-name" => label.presence || word(:trigger),
                "data-reui-emoji-picker-glyph-class" => css(:glyph), "data-reui-emoji-picker-image-class" => css(:image) })
      end

      # The button that opens the popup. It renders with picker.popup,
      # which comes right after it. Without a block it shows the value, or
      # a smiley; a block replaces that (picker.emoji inside it follows
      # the value).
      #
      # @param variant [Symbol] the button's variant (outline)
      # @param size [Symbol] the button's size (icon)
      # @param label [String] its name while there is no value
      # @param attributes [Hash] the button's own attributes; class: merges after its own
      # @return [String] nothing: the trigger renders with the popup
      def trigger(variant: :outline, size: :icon, label: nil, **attributes, &block)
        inner = block ? helpers.capture(&block) : emoji(class: css(:trigger_value)) { icon(:"face-slightly-smiling-plus") }
        @trigger = { variant:, size:, label:, attributes:, inner: }
        ""
      end

      # The popover: Poetry's popover holding a panel, with the trigger
      # written before it. Without a block the panel holds every part.
      #
      # @param side [Symbol] the side it opens on (bottom)
      # @param align [Symbol] its alignment (start)
      # @param side_offset [Integer] its distance from the trigger
      # @param label [String] its name (the picker's label:, or "Emoji picker")
      # @param attributes [Hash] the panel's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the trigger and the popover
      def popup(side: :bottom, align: :start, side_offset: 4, label: nil, **attributes, &block)
        spec = @trigger || raise(ArgumentError, "reui_emoji_picker: picker.popup goes right after picker.trigger")
        @trigger = nil
        popover = Poetry::Ui::Popover::Component.new(side:, align:, side_offset:, label: label.presence || panel_name,
                                                     content_class: css(:popup))
        render(popover) do |part|
          part.with_trigger(**trigger_options(spec)) { spec[:inner] }
          panel_tag(:popup, attributes, &block)
        end
      end

      # The picker in place: the surface the popup holds, for a page or a
      # card. Without a block it holds every part.
      #
      # @param attributes [Hash] the panel's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the panel
      def panel(**attributes, &block)
        panel_tag(:inline, attributes, &block)
      end

      # The row above the grid, for the search and anything beside it.
      def header(**attributes, &block)
        part_tag(:div, :header, {}, attributes, &block)
      end

      # The search: Poetry's input group with a search icon and a clear
      # button, the combobox over the grid.
      #
      # @param placeholder [String] its placeholder ("Search emoji")
      # @return [ActiveSupport::SafeBuffer] the search
      def search(placeholder: nil, **attributes)
        panel!(:search)
        input = helpers.poetry_input_group_input(
          type: "text", role: "combobox", placeholder: placeholder.presence || word(:search), disabled: disabled,
          "aria-label": word(:search), "aria-expanded": "true", "aria-controls": list_id, "aria-autocomplete": "list",
          autocomplete: "off", autocorrect: "off", autocapitalize: "off", spellcheck: "false", enterkeyhint: "search",
          "data-reui-emoji-picker-search": ""
        )
        clear = helpers.poetry_input_group_addon(align: :"inline-end", hidden: true, "data-reui-emoji-picker-clear": "") do
          helpers.poetry_input_group_button(size: :"icon-xs", label: word(:clear_search)) { icon(:x) }
        end
        attrs = part_attributes(:search, {}, attributes)
        render(Poetry::Ui::InputGroup::Component.new(**attrs.symbolize_keys)) do
          safe_join([ helpers.poetry_input_group_addon { icon(:search) }, input, clear ])
        end
      end

      # The category tabs: Poetry's tabs in their line variant, one icon
      # per section, disabled until the data arrives.
      def categories(**attributes)
        panel!(:categories)
        order = tab_order
        first = order.find { CATEGORIES.include?(it) } || order.first
        tabs = Poetry::Ui::Tabs::Component.new(variant: :line, label: word(:categories), default: first,
                                               "data-poetry--core--tabs-activate-on-focus-value": "false")
        inner = render(tabs) do |part|
          order.each { |key| part.with_tab(tab_icon(key), value: key, disabled: true, panel: false) }
        end
        part_tag(:div, :categories, {}, attributes) { inner }
      end

      # The grid: a listbox of sections the controller draws once the data
      # arrives, skeleton rows until then, the empty state of a search, a
      # failed load's state and the live region.
      def list(**attributes)
        panel!(:list)
        own = { "id" => list_id, "role" => "listbox", "aria-label" => word(:list), "aria-busy" => "true",
                "tabindex" => "-1" }
        box = part_tag(:div, :list, own, attributes) { safe_join([ loading, grid, empty_state ]) }
        safe_join([ box, error_state, templates,
                    element_tag(:div, "", **element_attributes(:status, { "role" => "status", "aria-live" => "polite" })) ])
      end

      # The row under the grid: the preview and the skin tone by default.
      def footer(**attributes, &block)
        part_tag(:div, :footer, {}, attributes, &block)
      end

      # The highlighted emoji, large, with its name and first shortcode;
      # the value while nothing is highlighted, else a hint.
      def preview(**attributes)
        panel!(:preview)
        shown = element_tag(:span, safe_join([
          element_tag(:span, "", **element_attributes(:glyph, { "class" => "#{css(:glyph)} #{css(:preview_glyph)}" })),
          element_tag(:span, safe_join([
            element_tag(:span, "", **element_attributes(:preview_label)),
            element_tag(:span, "", **element_attributes(:preview_code))
          ]), class: css(:preview_text))
        ]), **element_attributes(:preview_emoji, { "class" => "contents", "hidden" => true }))
        hint = element_tag(:span, safe_join([
          element_tag(:span, icon(:"face-slightly-smiling-plus"), class: css(:preview_icon)),
          element_tag(:span, word(:preview), class: css(:preview_hint))
        ]), **element_attributes(:preview_empty, { "class" => "contents" }))
        part_tag(:div, :preview, { "aria-hidden" => "true" }, attributes) { safe_join([ shown, hint ]) }
      end

      # The skin tone: a button with a hand in the tone that opens the six
      # tones in Poetry's dropdown menu.
      #
      # @param variant [Symbol] the button's variant (ghost)
      # @param size [Symbol] the button's size (icon-sm)
      # @return [ActiveSupport::SafeBuffer] the skin tone menu
      def skin_tone(variant: :ghost, size: :"icon-sm", **attributes)
        panel!(:skin_tone)
        given = attributes.transform_keys(&:to_s)
        menu = Poetry::Ui::DropdownMenu::Component.new(align: :end, content_class: "min-w-40")
        inner = render(menu) do |part|
          part.with_trigger(variant:, size:, label: "#{word(:skin_tone)}: #{tone_word(tone)}",
                            class: given.delete("class"), "data-reui-emoji-picker-tone-button": "") { tone_glyph(tone) }
          part.with_label { word(:skin_tone) }
          part.with_radio_group(value: tone.to_s, "data-reui-emoji-picker-tones": "") do |group|
            6.times { |each| group.with_radio_item(value: each.to_s) { safe_join([ tone_glyph(each), tone_word(each) ]) } }
          end
        end
        element_tag(:div, inner, **element_attributes(:skin_tone, { "class" => "contents" }.merge(given)))
      end

      # A value drawn the way the grid draws it, a custom image included:
      # the picker's value, or the one given. The block is what shows while
      # there is no value.
      #
      # @param value [String] a fixed emoji to draw, in place of the picker's value
      # @param toned [Boolean] with value:, draws it in the picker's skin tone
      # @return [ActiveSupport::SafeBuffer] the value
      def emoji(value: nil, toned: false, **attributes, &block)
        shown = value || value_text.presence
        own = {}
        own["data-placeholder"] = "" if shown.blank?
        own["data-reui-emoji-picker-fixed"] = value if value
        own["data-reui-emoji-picker-toned"] = "" if toned
        holder = element_tag(:span, shown.present? ? glyph_markup(shown) : "", "data-reui-emoji-picker-glyph-holder": "",
                                                                                  class: "contents", hidden: shown.blank?)
        placeholder = element_tag(:span, block ? helpers.capture(&block) : "",
                                  **element_attributes(:value_placeholder, { "class" => "contents", "hidden" => shown.present? }))
        part_tag(:span, :value, own, attributes) { safe_join([ holder, placeholder ]) }
      end

      private

      def stem = @stem ||= poetry_instance_id("reui-emoji-picker")
      def list_id = "#{stem}-list"

      def value_text = value.to_s

      def word(key, **interpolations)
        t("community.reui_emoji_picker.#{key}", default: WORDS.fetch(key), **interpolations)
      end

      def tone_word(index) = t("community.reui_emoji_picker.skin_tones.#{index}", default: TONE_WORDS[index])

      def panel_name = label.presence || word(:panel)

      def tone = default_skin_tone.to_i

      # The panel, holding the block's parts or every part.
      def panel_tag(surface, attributes, &block)
        raise ArgumentError, "reui_emoji_picker: a panel cannot sit inside another" if @surface

        @surface = surface
        own = { "data-surface" => surface.to_s, "data-size" => size.to_s, "data-columns" => column_count.zero? ? "auto" : column_count.to_s,
                "data-status" => "loading" }
        own.merge!("role" => "group", "aria-label" => panel_name) if surface == :inline
        own["data-disabled"] = "" if disabled
        part_tag(:div, :panel, own, attributes) { block ? helpers.capture(&block) : every_part }
      ensure
        @surface = nil
      end

      def every_part
        safe_join([ header { search }, categories, list, footer { safe_join([ preview, skin_tone ]) } ])
      end

      def panel!(part)
        raise ArgumentError, "reui_emoji_picker: picker.#{part} goes inside picker.panel or picker.popup" unless @surface
      end

      # The trigger's button options: Poetry's button, named by the value
      # (the controller names it by the emoji's label once the data loads).
      def trigger_options(spec)
        given = spec[:attributes].transform_keys(&:to_s)
        empty = spec[:label].presence || label.presence || word(:trigger)
        name = value_text.present? ? "#{label.presence || word(:trigger)}: #{value_text}" : empty
        options = { variant: spec[:variant], size: spec[:size], label: name, disabled: disabled,
                    "data-reui-emoji-picker-trigger": "", "data-reui-emoji-picker-empty-label": empty }
        options[:"data-placeholder"] = "" if value_text.blank?
        options.merge!("aria-invalid": "true", "data-invalid": "") if invalid
        options.merge(given.symbolize_keys)
      end

      def loading
        bar = render(Poetry::Ui::Skeleton::Component.new(class: css(:loading_bar)))
        dots = Array.new(rendered_columns * 5) do
          element_tag(:div, render(Poetry::Ui::Skeleton::Component.new(class: css(:loading_dot))), class: css(:loading_cell))
        end
        element_tag(:div, safe_join([ element_tag(:div, bar, class: css(:loading_header)), element_tag(:div, safe_join(dots), class: css(:rows)) ]),
                    **element_attributes(:loading, { "role" => "status", "aria-label" => word(:loading) }))
      end

      def grid = element_tag(:div, "", **element_attributes(:grid, { "hidden" => true }))

      def empty_state
        empty = render(Poetry::Ui::Empty::Component.new(media_variant: :icon, title_tag: :h3, class: css(:empty))) do |part|
          part.with_media { icon(:search) }
          part.with_title { word(:empty) }
          part.with_description { word(:empty_hint) }
        end
        element_tag(:div, empty, **element_attributes(:empty, { "role" => "option", "aria-disabled" => "true",
                                                                "aria-selected" => "false", "hidden" => true }))
      end

      def error_state
        retry_button = render(Poetry::Ui::Button::Component.new(variant: :outline, size: :sm, "data-reui-emoji-picker-retry": "")) do
          word(:retry)
        end
        empty = render(Poetry::Ui::Empty::Component.new(title_tag: :h3, class: css(:empty))) do |part|
          part.with_title { word(:error) }
          retry_button
        end
        element_tag(:div, empty, **element_attributes(:error, { "hidden" => true }))
      end

      # What the controller copies for each section and cell, so every
      # class is written here.
      def templates
        section = element_tag(:div, safe_join([
          element_tag(:div, "", **element_attributes(:section_header)),
          element_tag(:div, "", **element_attributes(:rows))
        ]), **element_attributes(:section, { "role" => "group" }))
        cell = element_tag(:div, element_tag(:span, "", **element_attributes(:glyph)),
                           **element_attributes(:emoji, { "role" => "option", "aria-selected" => "false" }))
        safe_join([ template_tag(:section, section), template_tag(:cell, cell) ])
      end

      def template_tag(kind, inner) = content_tag(:template, inner, "data-reui-emoji-picker-template": kind)

      # A glyph for a value the server knows how to draw: a custom emoji's
      # image, or the emoji as text.
      def glyph_markup(text)
        custom = custom_list.find { |emoji| ":#{emoji[:shortcodes].first}:" == text }
        inner = custom ? tag.img(src: custom[:src], alt: "", width: 64, height: 64, draggable: "false", **element_attributes(:image)) : text
        element_tag(:span, inner, **element_attributes(:glyph))
      end

      def tone_glyph(index)
        element_tag(:span, HAND + TONE_MODIFIERS[index],
                    **element_attributes(:glyph, { "aria-hidden" => "true", "class" => "#{css(:glyph)} #{css(:tone_glyph)}",
                                                   "data-reui-emoji-picker-tone-glyph" => "" }))
      end

      def icon(name, **options) = render(Poetry::Ui::Icon::Component.new(name:, **options))

      # A tab's content: its icon named by its section, or a custom
      # category's image.
      def tab_icon(key)
        custom = custom_category_list.find { it[:id] == key }
        name = custom&.dig(:label) || (CATEGORIES.include?(key) ? word(key.to_sym) : nil) ||
               (key == "recent" ? word(recent_mode == :recent ? :recent : :frequent) : word(:custom))
        if custom&.dig(:src)
          tag.img(src: custom[:src], alt: name, width: 16, height: 16, class: css(:category_image))
        else
          icon((custom&.dig(:icon) || CATEGORY_ICONS[key] || CATEGORY_ICONS["custom"]).to_sym, label: name)
        end
      end

      # The sections' order: categories:, or recent, the custom ones and
      # the nine categories.
      def tab_order
        order = Array(sections).map(&:to_s).presence ||
                [ "recent", *custom_category_list.map { it[:id] }, *custom_list.map { it[:category] }, *CATEGORIES ]
        order.uniq
      end

      def category_order = Array(sections).map(&:to_s)

      def custom_list
        @custom_list ||= Array(custom_emojis).map do |emoji|
          emoji = emoji.to_h.symbolize_keys
          id = emoji.fetch(:id).to_s
          { id:, label: emoji[:label].to_s, src: emoji.fetch(:src).to_s, tags: Array(emoji[:tags]).map(&:to_s),
            shortcodes: Array(emoji[:shortcodes]).map(&:to_s).presence || [ id ],
            category: (emoji[:category].presence || "custom").to_s }
        end
      end

      def custom_category_list
        @custom_category_list ||= Array(custom_categories).map do |category|
          category = category.to_h.symbolize_keys
          { id: category.fetch(:id).to_s, label: category[:label].to_s, icon: category[:icon]&.to_s,
            src: category[:src]&.to_s }.compact
        end
      end

      def shortcode_presets = shortcodes == false ? [] : Array(shortcodes).map(&:to_s)
      def emoji_version_text = emoji_version.to_s
      def recent_mode_text = recent_mode.to_s
      def recent_limit_number = recent_limit.nil? ? -1 : recent_limit.to_i
      def recent_key_text = recent_storage_key.to_s
      def tone_key_text = skin_tone_storage_key.to_s
      def insert_into_text = insert_into.to_s

      def recent_list
        Array(recent).map { |entry| entry.to_h.symbolize_keys.then { { id: it.fetch(:id).to_s, count: (it[:count] || 1).to_i } } }
      end

      # Cells per row; 0 for auto.
      def column_count = columns.to_s == "auto" ? 0 : columns.to_i

      # The skeleton's columns: auto shows the default eight.
      def rendered_columns = column_count.zero? ? 8 : column_count

      # The words the browser writes.
      def client_labels
        words = WORDS.keys.to_h { |key| [ key.to_s.camelize(:lower), word(key, count: "%{count}", label: "%{label}") ] }
        words.merge("skinTones" => Array.new(6) { tone_word(it) })
      end

      def field
        return "" unless name.present? || required

        attrs = { "type" => required ? "text" : "hidden", "name" => name, "form" => form, "value" => value_text,
                  "tabindex" => "-1", "aria-hidden" => "true" }.compact
        attrs["required"] = true if required
        attrs["disabled"] = true if disabled
        tag.input(**element_attributes(:field, attrs))
      end

      # The block's markup in the part's element.
      def part_tag(name, part, own, attributes, &block)
        inner = block ? helpers.capture(&block) : ""
        element_tag(name, inner, **part_attributes(part, own, attributes))
      end

      # A part's attributes: its slot and classes, the caller's classes
      # merged after its own, its state, then the caller's other attributes.
      def part_attributes(part, own, attributes)
        attributes = attributes.transform_keys(&:to_s)
        given = attributes.delete("class")
        element_attributes(part, { "class" => classnames(css(part), given) }.merge(own).merge(attributes))
      end

      def columns_known
        return if columns.to_s == "auto" || COLUMNS.cover?(columns.to_i)

        errors.add(:columns, "takes #{COLUMNS.first} to #{COLUMNS.last} or :auto")
      end

      def shortcodes_known
        stray = shortcode_presets - SHORTCODE_PRESETS
        errors.add(:shortcodes, "takes #{SHORTCODE_PRESETS.join(", ")} or false, not #{stray.join(", ")}") if stray.any?
      end
    end
  end
end
