# frozen_string_literal: true

module Community
  module ReuiCascader
    # A cascader: a picker over a tree of options. Pressed, its trigger
    # opens a panel with a search field over one level of the tree at a
    # time (drill mode: a branch opens its level, the back button and the
    # trail go up) or over the whole tree with branches that expand in
    # place (tree mode). A leaf is chosen, or with multiple: many are, a
    # branch reading partly chosen when cascade: carries a choice through
    # its subtree. The block yields the cascader and its parts, each
    # rendered where it is written: trigger (holding selection), popup (the
    # popover) holding panel, and in the panel nav (holding input),
    # breadcrumb, empty, list (holding rows) and status. Without a block
    # the cascader renders that arrangement. inline: true renders the panel
    # in place, open, with no trigger or popover of its own.
    #
    # A node is a hash: value:, label:, and optionally icon: (a Lucide
    # name, or markup), description:, children:, disabled:, count:,
    # keywords: (more words a search matches) and has_children: (a branch
    # whose children url: loads). Every row is rendered on the server,
    # depth first, and the controller shows the ones the level, the open
    # branches and the query call for.
    #
    # In the browser: arrows move through the rows (the field keeps focus,
    # the row is its active descendant), Right or Enter opens a branch,
    # Left (or Backspace on an empty search) goes up, Enter chooses, typing
    # searches (search_scope: :level the level, :deep below it too,
    # :global the whole tree), Escape closes and returns focus to the
    # trigger. A person's choice dispatches community--reui-cascader:change
    # with { value, path, reason, node }; a level opened or left dispatches
    # :navigate with { path, reason }, and a branch expanded or collapsed
    # :expand with { expanded, value, open }.
    #
    # Adapted from ReUI's cascader (MIT, Copyright (c) 2025 Keenthemes Inc),
    # https://github.com/keenthemes/reui. The original's parts are the
    # yielded cascader's methods (CascaderContent is popup, CascaderValue is
    # selection and CascaderItems is rows, as content is the block and
    # value: and items: are options); its contexts are the controller's
    # state, its lib is Tree here and the controller's search there, its
    # async loader is url: (the server renders each level's rows), and its
    # i18n labels are t("community.reui_cascader.<key>").
    #
    # @example An attribute picker, one level at a time
    #   <%= reui_cascader(items: @attributes, id: "attribute") do |cascader| %>
    #     <%= cascader.trigger("aria-label": "Attribute", class: "w-72") do %>
    #       <%= cascader.selection(placeholder: "Select an attribute") %>
    #     <% end %>
    #     <%= cascader.popup(class: "w-80") do %>
    #       <%= cascader.panel do %>
    #         <%= cascader.nav { cascader.input } %>
    #         <%= cascader.breadcrumb %>
    #         <%= cascader.empty %>
    #         <%= cascader.list { cascader.rows } %>
    #         <%= cascader.status %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    # @example Shipping zones as a tree, a branch chosen with its subtree
    #   <%= reui_cascader(items: @zones, mode: :tree, multiple: true, cascade: true, selectable: :any,
    #                     expanded: [ "europe" ], name: "zones", placeholder: "Select shipping destinations",
    #                     trigger_label: "Shipping destinations") %>
    # @example The panel alone, inside a page's own popover
    #   <%= reui_cascader(items: @fields, inline: true, indicator: false, search_scope: :global) do |cascader| %>
    #     <%= cascader.panel do %>
    #       <%= cascader.nav { cascader.input } %>
    #       <%= cascader.breadcrumb %>
    #       <%= cascader.empty %>
    #       <%= cascader.list { cascader.rows } %>
    #       <%= cascader.status %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :reui_cascader

      IDENTIFIER = :"community--reui-cascader"
      SEARCH_SCOPES = %i[level deep global].freeze
      DISPLAYS = %i[path leaf count list].freeze
      COLLAPSES = %i[middle start none].freeze
      STRATEGIES = %i[all parent child].freeze

      # The modes the component renders. An add-on registers its own (the
      # columns add-on, :columns) with Component.register_mode.
      def self.modes = @modes ||= %i[drill tree]

      # Lets an add-on render the cascader in a mode of its own.
      #
      # @param mode [Symbol]
      # @return [Array<Symbol>] the modes
      def self.register_mode(mode)
        modes << mode.to_sym unless modes.include?(mode.to_sym)
        modes
      end

      # The words a host can translate under community.reui_cascader.
      WORDS = {
        placeholder: "Select...", search: "Search...", search_in: "Search %{label}...", back: "Back",
        loading: "Loading...", loading_more: "Loading more...", load_more: "Load more",
        error: "Could not load items.", retry: "Retry", empty: "No results found.",
        selected_count: "%{count} selected", breadcrumb: "Breadcrumb", path_separator: "/",
        root_level: "Top level", item: "%{count} item", items: "%{count} items", branch: "submenu",
        panel: "Options", searching: "Searching...",
        hint_drill: "Use the Right Arrow key to open a branch and the Left Arrow key to go back.",
        hint_tree: "Use the Right Arrow key to expand and the Left Arrow key to collapse.",
        root_announcement: "Top level, %{items}", level_announcement: "%{label}, level %{depth}, %{items}",
        expanded_announcement: "%{label} expanded, %{items}", collapsed_announcement: "%{label} collapsed",
        result: "1 result", results: "%{count} results", max_reached: "Selection limit of %{max} reached",
        cascade_selected: "%{label} selected, %{items} followed",
        cascade_deselected: "%{label} deselected, %{items} followed"
      }.freeze

      AGENT_RULES = [
        "items: is a tree of { value:, label:, icon:, description:, children:, disabled:, count:, keywords: } " \
        "hashes; icon: is a Lucide name or markup. Values are unique across the tree.",
        "Without a block it renders the trigger and the panel; with one, write the parts: cascader.trigger " \
        "{ cascader.selection }, cascader.popup { cascader.panel { nav { input }, breadcrumb, empty, " \
        "list { rows }, status } }.",
        "value: is the chosen value (an array with multiple: true); name: submits it. Listen for " \
        "community--reui-cascader:change (detail { value, path, reason }) to act on a person's choice.",
        "mode: :tree shows the whole tree with branches that expand (expanded: opens some); " \
        "multiple: true with cascade: true and selectable: :any chooses a branch with its subtree.",
        "inline: true renders the panel in place with no trigger or popover, for a page's own popover.",
        "Give every trigger a name (trigger_label: or \"aria-label\":): its text is the value, not what the field is for."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            value :value, from: :value_payload
            value :path, from: :path_payload
            value :expanded, from: :expanded_payload
            value :mode, from: :mode_payload
            value :multiple
            value :cascade
            value :max, from: :max_payload
            value :search_scope, from: :search_scope_payload
            value :close_on_select
            value :reveal_selected
            value :inline
            value :url, from: :url_payload
            value :panel, from: :panel_id
            value :name, from: :name_payload
            value :labels, from: :labels_payload
            action :command, on: :command
            action :opened, on: "poetry:popover:open"
            action :closed, on: "poetry:popover:closed"
            action :morphed, on: "turbo:morph-element"
          end
        end
        on(:value) { controller(IDENTIFIER) { target :display } }
        on(:fields) { controller(IDENTIFIER) { target :fields } }
      end

      option :items, ActiveModel::Type::Value.new, default: [].freeze,
                                                   doc: "The tree: node hashes, each with its children:."
      option :value, ActiveModel::Type::Value.new,
             doc: "The chosen value; an array of them with multiple: true. Nothing chosen when blank."
      option :multiple, :boolean, default: false, doc: "Chooses many values: rows take a checkbox and the panel stays open."
      option :max, :integer, doc: "With multiple:, the most values a person may choose."
      option :cascade, :boolean, default: false,
                                 doc: "With multiple: and selectable: :any, choosing a branch chooses its subtree, and a " \
                                      "branch reads partly chosen while some of it is."
      option :selectable, ActiveModel::Type::Value.new, default: :leaf,
                                                        doc: "Which nodes may be chosen: :leaf, :any, or a callable asked " \
                                                             "with the node's hash."
      option :mode, :symbol, default: :drill, doc: "drill shows one level at a time; tree the whole tree, branches expanding."
      option :search_scope, :symbol, default: :level,
                                     doc: "What a query searches: the level on screen, deep below it too, or global the " \
                                          "whole tree."
      option :indicator, :boolean, default: true,
                                   doc: "Draws the single choice's check and keeps its gutter; false leaves both out."
      option :path, ActiveModel::Type::Value.new, default: [].freeze,
                                                  doc: "The level the panel starts on: the values from the top down."
      option :expanded, ActiveModel::Type::Value.new, default: [].freeze, doc: "In tree mode, the branches shown open."
      option :inline, :boolean, default: false,
                                doc: "Renders the panel in place, always open, with no trigger or popover of its own."
      option :close_on_select, :boolean, default: true, doc: "A single choice closes the popover."
      option :reveal_selected, :boolean, default: true, doc: "Opening goes to the level holding the choice."
      option :name, :string, doc: "The form parameter the value submits as (name[] with multiple:)."
      option :disabled, :boolean, default: false, doc: "The trigger cannot be pressed."
      option :placeholder, :string, doc: "The trigger's words while nothing is chosen, when the block writes none."
      option :trigger_label, :string, doc: "The trigger's accessible name, when the block writes no trigger."
      option :url, :string,
             doc: "Where a level is loaded from: a GET with ?parent=<value> (none for the top) and &cursor=, answered " \
                  "with reui_cascader(level:) rows."
      option :level, :string,
             doc: "Renders only the rows of items: under this parent value, as a url: answers; the top level is \"\"."
      option :cursor, :string, doc: "With level:, the page these rows answer."
      option :next_cursor, :string, doc: "With level:, the next page's cursor: a Load more row asks for it."

      validates :search_scope, inclusion: { in: SEARCH_SCOPES }
      validate :mode_known
      validate :max_positive

      part "reui-cascader", "The root: the trigger and its popover, or the panel inline",
           states: { "data-mode" => "the mode", "data-empty" => "nothing is chosen", "data-inline" => "inline: true" }
      part "reui-cascader-trigger-icon", "The trigger's chevron"
      part "reui-cascader-value", "cascader.selection: the chosen path, the count, or the placeholder",
           states: { "data-display" => { condition: "always", values: DISPLAYS.map(&:to_s) } }
      part "reui-cascader-panel", "cascader.panel: the nav, the list and anything after it; the controller works here",
           states: { "data-mode" => "the mode", "data-unloaded" => "the top level is still to be loaded" }
      part "reui-cascader-nav", "cascader.nav: the search row's band"
      part "reui-cascader-input-row", "The back button, the field and the key hint"
      part "reui-cascader-back", "Goes up a level; hidden at the top"
      part "reui-cascader-input", "cascader.input: the search field, the list's combobox"
      part "reui-cascader-hint", "The key hint the field is described by"
      part "reui-cascader-breadcrumb", "cascader.breadcrumb: the trail to the level on screen; hidden at the top"
      part "reui-cascader-crumb", "One step of the trail: a button, or the current level"
      part "reui-cascader-empty", "cascader.empty: what the list says when it has no rows",
           states: { "data-state" => { condition: "always", values: %w[empty loading error] } }
      part "reui-cascader-retry", "Loads a level that failed again"
      part "reui-cascader-list-shell", "The list's bound"
      part "reui-cascader-list", "cascader.list: the listbox (a tree in tree mode) the rows sit in",
           states: { "data-search" => "deep while a deep or global search lists rows from many levels" }
      part "reui-cascader-item", "One row: data-value, data-parent, data-depth, and data-branch on a branch",
           states: { "data-state" => { condition: "always", values: %w[selected partial unselected] },
                     "data-selected" => "the row is chosen", "data-indeterminate" => "some of the branch is chosen",
                     "data-highlighted" => "the active row", "data-disabled" => "it or an ancestor is disabled",
                     "data-expanded" => "an open branch in tree mode", "data-more" => "the Load more row" }
      part "reui-cascader-item-icon", "The row's icon"
      part "reui-cascader-item-label", "The row's label"
      part "reui-cascader-item-description", "The line under the label"
      part "reui-cascader-item-path", "The row's ancestors, shown under a deep search's hit"
      part "reui-cascader-item-details", "What a screen reader hears after the label: the count and that it opens"
      part "reui-cascader-item-count", "A branch's count, or the chosen count under it with multiple:",
           states: { "data-selected-count" => "the number counts chosen values" }
      part "reui-cascader-item-chevron", "A drill branch's chevron; a spinner while its level loads",
           states: { "data-state" => { condition: "always", values: %w[idle loading error] } }
      part "reui-cascader-item-expander", "A tree branch's expander",
           states: { "data-state" => { condition: "always", values: %w[idle loading error] } }
      part "reui-cascader-item-indicator", "The check of a single choice, or the checkbox of many"
      part "reui-cascader-item-checkbox", "The checkbox, leading in a tree"
      part "reui-cascader-item-body", "The label, description and path, stacked"
      part "reui-cascader-item-path-part", "One ancestor in a row's path"
      part "reui-cascader-item-trailing", "A drill branch's count and chevron"
      part "reui-cascader-expander-spacer", "A tree leaf's empty expander box, keeping the labels in line"
      part "reui-cascader-checkbox-spacer", "The box's room on a tree row nobody may choose"
      part "reui-cascader-empty-text", "The empty state's words"
      part "reui-cascader-empty-loading", "The words while the level loads"
      part "reui-cascader-empty-error", "The words and Retry when the level failed"
      part "reui-cascader-list-bounds", "The list's height: the room under the trigger, 24rem at most"
      part "reui-cascader-list-scroll", "The list's scrollport"
      part "reui-cascader-more-text", "The Load more row's words"
      part "reui-cascader-more-loading", "The Load more row's words while it loads"
      part "reui-cascader-more-error", "The Load more row's words when it failed"
      part "reui-cascader-more-retry", "The Load more row's Retry"
      part "reui-cascader-value-placeholder", "The trigger's words while nothing is chosen"
      part "reui-cascader-value-icon", "The chosen node's icon in the trigger"
      part "reui-cascader-value-list", "A :list value: the names and the count"
      part "reui-cascader-value-names", "The chosen names, joined"
      part "reui-cascader-value-count", "The number of chosen leaves"
      part "reui-cascader-group", "cascader.group: a named run of composed rows"
      part "reui-cascader-label", "cascader.label: a heading, the group's name inside one"
      part "reui-cascader-separator", "cascader.separator: a rule between runs"
      part "reui-cascader-status", "cascader.status: the polite live region naming the level and the results"
      part "reui-cascader-fields", "The hidden inputs that submit the value with name:"
      part "reui-cascader-templates", "The pieces the controller builds the value and the trail from"
      part "reui-cascader-level", "A url: answer: the rows of one level (and its Load more row) in a template",
           states: { "data-parent" => "the parent value", "data-cursor" => "the page asked for",
                     "data-next-cursor" => "the next page's cursor" }

      # Reads the block, then renders the cascader around what it wrote.
      # @api private
      def call
        return level_template if level

        written = content.presence
        body = inline ? [ written || panel_arrangement ] : [ popover, written ]
        element_tag(:div, safe_join([ *body, fields, templates ]), **root_attributes)
      end

      # The root: its mode, whether anything is chosen.
      def root_attributes
        own = { "data-mode" => mode.to_s }
        own["data-empty"] = "" if selected_values.empty?
        own["data-inline"] = "" if inline
        super(own)
      end

      # The trigger: an outline button holding the block (cascader.selection)
      # and the chevron. Records it for the popover; renders nothing here.
      #
      # @param show_icon [Boolean, Symbol] draws the chevron; :empty only while nothing is chosen
      # @param attributes [Hash] the button's options and attributes; class: merges after its own
      # @return [String] nothing: the popover renders the trigger
      def trigger(show_icon: true, **attributes, &block)
        inner = block ? helpers.capture(&block) : selection
        icon = show_icon ? icon_tag(:"chevron-down", :trigger_icon, "data-slot" => "reui-cascader-trigger-icon", class: (css(:trigger_icon_empty) if show_icon == :empty)) : nil
        given = attributes.transform_keys(&:to_s)
        @trigger_options = { "variant" => :outline, "disabled" => disabled, "data-reui-cascader-trigger" => "" }
                           .merge(given).merge("class" => classnames(css(:trigger), given["class"]))
        @trigger_html = safe_join([ inner, icon ].compact)
        ""
      end

      # The trigger's text: the chosen path, the count, the list of names,
      # or the placeholder.
      #
      # @param placeholder [String] the words while nothing is chosen
      # @param display [Symbol] :path (the trail), :leaf (the node alone),
      #   :count (how many) or :list (the names, joined)
      # @param max_segments [Integer] the most steps of the path shown
      # @param collapse [Symbol] where a long path folds: :middle, :start or :none
      # @param show_icon [Boolean] draws the chosen node's icon first
      # @param strategy [Symbol] for :list, which names: :all, :parent (a
      #   chosen branch stands for its subtree) or :child (the deepest only)
      # @param count [Hash] for :list, words for the number of chosen
      #   leaves after the names: { one: "%{count} country", other: "%{count} countries" }
      # @return [ActiveSupport::SafeBuffer] the span
      def selection(placeholder: nil, display: :path, max_segments: 3, collapse: :middle, show_icon: true, strategy: :all,
                count: nil, **attributes)
        settings = { placeholder: placeholder.presence || self.placeholder.presence || say(:placeholder),
                     display: display.to_sym, max_segments: max_segments.to_i, collapse: collapse.to_sym,
                     show_icon: show_icon ? true : false, strategy: strategy.to_sym, count: count&.to_h&.transform_keys(&:to_s) }
        own = { "data-display" => settings[:display].to_s, "data-placeholder" => settings[:placeholder],
                "data-max-segments" => settings[:max_segments].to_s, "data-collapse" => settings[:collapse].to_s,
                "data-strategy" => settings[:strategy].to_s }
        own["data-show-icon"] = "" if settings[:show_icon]
        own["data-count"] = settings[:count].to_json if settings[:count]
        part_tag(:span, :value, own, attributes) { value_markup(settings) }
      end

      # The popover's panel surface (the original's CascaderContent; content
      # is the block). Records it for the popover; inline it renders the
      # block where it is written.
      #
      # @param attributes [Hash] class: (a width) merges after its own
      # @return [String, ActiveSupport::SafeBuffer]
      def popup(**attributes, &block)
        html = block ? helpers.capture(&block) : panel_arrangement
        return html if inline

        @content_class = classnames(css(:content), attributes.delete(:class) || attributes.delete("class"))
        @content_html = html
        ""
      end

      # The panel: the nav, the list and what follows it. The controller
      # finds it by its id and listens on it, wherever the popover puts it.
      #
      # @return [ActiveSupport::SafeBuffer]
      def panel(**attributes, &block)
        own = { "id" => panel_id, "data-mode" => mode.to_s }
        own["data-unloaded"] = "" if top_unloaded?
        given = attributes.transform_keys(&:to_s)
        given["class"] = classnames(css(:inline_panel), given["class"]) if inline
        part_tag(:div, :panel, own, given, &block)
      end

      # The band the search row sits in.
      def nav(**attributes, &block) = part_tag(:div, :nav, {}, attributes, &block)

      # The search field: the list's combobox, with the back button before
      # it (hidden at the top) and the key hint it is described by.
      #
      # @param show_back [Boolean] renders the back button (drill mode only)
      # @param placeholder [String] the field's placeholder; "Search <level>..." by default
      # @return [ActiveSupport::SafeBuffer]
      def input(show_back: true, placeholder: nil, **attributes)
        own = { "type" => "text", "role" => "combobox", "autocomplete" => "off", "spellcheck" => "false",
                "aria-autocomplete" => "list", "aria-expanded" => "true", "aria-controls" => list_id,
                "aria-describedby" => hint_id, "placeholder" => placeholder.presence || search_placeholder }
        own["data-placeholder"] = placeholder if placeholder.present?
        own["aria-haspopup"] = "tree" if tree_mode?
        field = element_tag(:input, nil, **part_attributes(:input, own, attributes))
        back = show_back && !tree_mode? ? back_button : nil
        hint = element_tag(:span, say(tree_mode? ? :hint_tree : :hint_drill),
                           **element_attributes(:hint, { "id" => hint_id }))
        element_tag(:div, safe_join([ back, field, hint ].compact), **element_attributes(:input_row))
      end

      # The trail to the level on screen, the current level last. Hidden at
      # the top and in tree mode; the controller rebuilds it as the level
      # changes.
      #
      # @param max_segments [Integer] the most steps shown before the middle folds
      # @param collapse [Symbol] :middle, :start or :none
      # @param interactive [Boolean] a step is a button that goes back to it
      # @return [ActiveSupport::SafeBuffer]
      def breadcrumb(max_segments: 3, collapse: :middle, interactive: true, **attributes)
        own = { "aria-label" => say(:breadcrumb), "data-max-segments" => max_segments.to_s,
                "data-collapse" => collapse.to_s }
        own["data-interactive"] = "" if interactive
        own["hidden"] = true if tree_mode? || current_path.empty?
        trail = crumbs(max_segments.to_i, collapse.to_sym, interactive)
        part_tag(:nav, :breadcrumb, own, attributes) { trail }
      end

      # What the list says with no rows: the block (or "No results
      # found."), "Loading..." while a level loads, or the error and Retry.
      #
      # @return [ActiveSupport::SafeBuffer]
      def empty(**attributes, &block)
        text = block ? helpers.capture(&block) : say(:empty)
        own = { "data-state" => top_unloaded? ? "loading" : "empty" }
        own["hidden"] = true unless rows_hidden_at_start?
        error = element_tag(:span, safe_join([ element_tag(:span, say(:error)), retry_button ]),
                            **element_attributes(:empty_error))
        part_tag(:div, :empty, own, attributes) do
          safe_join([ element_tag(:span, text, **element_attributes(:empty_text)),
                      element_tag(:span, say(:loading), **element_attributes(:empty_loading)), error ])
        end
      end

      # The scrolling listbox (a tree in tree mode), named by the level on
      # screen. Its block writes the rows: cascader.rows.
      #
      # @return [ActiveSupport::SafeBuffer]
      def list(**attributes, &block)
        own = { "id" => list_id, "role" => tree_mode? ? "tree" : "listbox", "aria-label" => list_name }
        own["aria-multiselectable"] = "true" if multiple
        rows = part_tag(:div, :list, own, attributes, &block)
        scroll = element_tag(:div, rows, **element_attributes(:list_scroll))
        bounds = element_tag(:div, scroll, **element_attributes(:list_bounds))
        element_tag(:div, bounds, **element_attributes(:list_shell))
      end

      # Every row of the tree, depth first, the ones the level (or the open
      # branches) calls for shown. A block replaces each row's label: it is
      # given the node's hash and writes what stands in the label's place.
      #
      # @return [ActiveSupport::SafeBuffer]
      def rows(&label_block)
        @label_block = label_block
        safe_join(tree.all.map { |node| row(node) })
      ensure
        @label_block = nil
      end

      # A named run of composed rows: its cascader.label names it.
      def group(**attributes, &block)
        @group_label_id = "#{stem}-group-#{@group_count = @group_count.to_i + 1}"
        part_tag(:div, :group, { "role" => "group", "aria-labelledby" => @group_label_id }, attributes, &block)
      ensure
        @group_label_id = nil
      end

      # A heading over a run of rows; inside a group, the group's name.
      def label(**attributes, &block)
        own = @group_label_id ? { "id" => @group_label_id } : {}
        part_tag(:div, :label, own, attributes, &block)
      end

      # A rule between runs, for the eye only.
      def separator(**attributes)
        element_tag(:div, "", **part_attributes(:separator, { "role" => "presentation", "aria-hidden" => "true" },
                                                attributes))
      end

      # The polite live region the controller speaks the level and the
      # results through.
      def status(**attributes)
        own = { "role" => "status", "aria-live" => "polite", "aria-atomic" => "true" }
        element_tag(:div, "", **part_attributes(:status, own, attributes))
      end

      # @api private
      def value_payload = selected_values
      # @api private
      def path_payload = current_path
      # @api private
      def expanded_payload = expanded_values
      # @api private
      def mode_payload = mode.to_s
      # @api private
      def max_payload = max.to_i
      # @api private
      def search_scope_payload = search_scope.to_s
      # @api private
      def url_payload = url.to_s
      # @api private
      def name_payload = name.to_s

      # The panel's id: where the controller finds it.
      # @api private
      def panel_id = "#{stem}-panel"

      # The words the controller writes, with their placeholders.
      # @api private
      def labels_payload
        WORDS.keys.excluding(:placeholder).index_with { |key| say(key, raw: true) }
      end

      private

      def tree = @tree ||= Tree.new(attribute("items"), parent: level.nil? ? nil : level.to_s.presence)
      def tree_mode? = mode.to_sym == :tree
      def stem = @stem ||= poetry_instance_id("reui-cascader")
      def list_id = "#{stem}-list"
      def hint_id = "#{stem}-hint"

      def say(key, raw: false, **values)
        text = t("community.reui_cascader.#{key}", default: WORDS.fetch(key))
        return text if raw

        values.reduce(text) { |words, (name, given)| words.gsub("%{#{name}}", given.to_s) }
      end

      def items_text(count) = say(count == 1 ? :item : :items, count: count)

      def selected_values
        @selected_values ||= Array(attribute("value")).flatten.map(&:to_s).reject(&:empty?).then { multiple ? _1 : _1.first(1) }
      end

      def selected_set = @selected_set ||= selected_values.to_set
      def descendants = @descendants ||= tree.selected_descendants(selected_values)

      # Partly chosen branches: some chosen below and not chosen themselves.
      def partial_set
        @partial_set ||= cascade && multiple ? descendants.select { |key, n| n.positive? && !selected_set.include?(key) }.keys.to_set : Set.new
      end

      def current_path
        @current_path ||= tree_mode? ? [] : Array(path).map(&:to_s).select { |entry| tree[entry] }
      end

      def expanded_values = @expanded_values ||= Array(expanded).map(&:to_s)
      def expanded_set = @expanded_set ||= expanded_values.to_set
      def current_parent = current_path.last

      def top_unloaded? = url.present? && tree.roots.empty?

      # Whether no row shows when the page loads.
      def rows_hidden_at_start? = tree.all.none? { |node| shown?(node) }

      # The row's place at load: its level is the one on screen, or every
      # ancestor of it is open in a tree.
      def shown?(node)
        if tree_mode?
          tree.path(node.value)[0...-1].all? { |ancestor| expanded_set.include?(ancestor.value) }
        else
          tree.parent_value(node) == current_parent
        end
      end

      def search_placeholder
        parent = current_parent && tree[current_parent]
        return say(:search) if parent.nil? || search_scope.to_sym == :global

        say(:search_in, label: parent.label)
      end

      def list_name = (current_parent && tree[current_parent]&.label) || say(:root_level)

      # The panel as the docs examples arrange it, for a cascader whose
      # block writes no popup.
      def panel_arrangement
        panel do
          safe_join([ nav { input(show_back: !tree_mode?) }, (breadcrumb unless tree_mode?), empty,
                      list { rows }, status ].compact)
        end
      end

      # Poetry's popover around the recorded trigger and panel.
      def popover
        trigger("aria-label": trigger_label.presence) { selection } unless @trigger_html
        popup unless @content_html
        options = @trigger_options.symbolize_keys
        trigger_html = @trigger_html
        content_html = @content_html
        render(Poetry::Ui::Popover::Component.new(label: say(:panel), align: :start, side_offset: 6,
                                                  content_class: @content_class)) do |popover|
          popover.with_trigger(**options) { trigger_html }
          content_html
        end
      end

      def back_button
        icon = icon_tag(:"chevron-left", :back_icon)
        own = { "type" => "button", "aria-label" => say(:back) }
        own["hidden"] = true if current_path.empty?
        element_tag(:button, icon, **element_attributes(:back, own))
      end

      def retry_button
        element_tag(:button, say(:retry), **element_attributes(:retry, { "type" => "button" }))
      end

      # The hidden inputs a form submits.
      def fields
        inputs = name.present? ? selected_values.map { |entry| hidden_input(entry) } : []
        element_tag(:div, safe_join(inputs), **element_attributes(:fields, { "hidden" => true }))
      end

      def hidden_input(entry)
        element_tag(:input, nil, "type" => "hidden", "name" => multiple ? "#{name}[]" : name, "value" => entry)
      end

      # A row and its parts, as the original's CascaderItem draws them.
      def row(node)
        state = row_state(node)
        element_tag(:div, row_body(node, state), **row_attributes(node, state))
      end

      def row_state(node)
        branch = tree.branch?(node)
        selected = selected_set.include?(node.value)
        chosen_below = branch ? descendants[node.value] : 0
        { branch: branch, selectable: tree.selectable?(node, selectable), disabled: tree.disabled?(node),
          selected: selected, partial: !selected && partial_set.include?(node.value),
          expanded: tree_mode? && branch && expanded_set.include?(node.value), count: branch ? tree.count(node) : 0,
          chosen_below: chosen_below, depth: tree.depth(node) }
      end

      def row_attributes(node, state)
        attrs = {
          "id" => next_option_id, "role" => tree_mode? ? "treeitem" : "option", "data-value" => node.value,
          "data-label" => node.label, "data-parent" => tree.parent_value(node).to_s, "data-depth" => state[:depth].to_s,
          "data-count" => state[:count].to_s, "aria-selected" => state[:selected].to_s,
          "data-state" => if state[:selected] then "selected" else state[:partial] ? "partial" : "unselected" end
        }
        attrs["data-keywords"] = node.keywords.join("\n") if node.keywords.any?
        attrs["data-branch"] = "" if state[:branch]
        attrs["data-unloaded"] = "" if tree.unloaded?(node)
        attrs["data-selectable"] = "" if state[:selectable]
        attrs.merge!("data-disabled" => "", "aria-disabled" => "true") if state[:disabled]
        attrs["data-selected"] = "" if state[:selected]
        attrs.merge!("data-indeterminate" => "", "aria-checked" => "mixed") if state[:partial]
        tree_attributes(node, state, attrs) if tree_mode?
        attrs["hidden"] = true unless level || shown?(node)
        attrs["class"] = classnames(css(:item), css(gutter?(state) ? :item_gutter : :item_flush),
                                    (css(:item_tree) if tree_mode?))
        element_attributes(:item, attrs)
      end

      def tree_attributes(node, state, attrs)
        size, position = tree.position(node)
        attrs.merge!("aria-level" => (state[:depth] + 1).to_s, "aria-setsize" => size.to_s,
                     "aria-posinset" => position.to_s)
        attrs["aria-expanded"] = state[:expanded].to_s if state[:branch]
        attrs["data-expanded"] = "" if state[:expanded]
      end

      # The end gutter a check or a box needs, held per list: none when the
      # tree's box leads the row, when indicator: false drops the check, and
      # on a branch nobody may choose.
      def gutter?(state)
        return false if tree_mode? && multiple
        return false unless indicator || multiple

        !(state[:branch] && selectable.to_s == "leaf")
      end

      def row_body(node, state)
        safe_join([ *leading(state), item_icon(node), item_body(node), item_details(state), *trailing(state),
                    item_indicator(state) ].compact)
      end

      # A tree row leads with its expander (a spacer on a leaf), then with
      # multiple: its checkbox.
      def leading(state)
        return [] unless tree_mode?

        expander = if state[:branch]
                     affordance(:expander, :"chevron-right", :expander_icon, "reui-cascader-item-expander", hover: true)
        else
                     element_tag(:span, "", **element_attributes(:expander_spacer, { "aria-hidden" => "true" }))
        end
        box = if multiple
                state[:selectable] ? checkbox : element_tag(:span, "", **element_attributes(:checkbox_spacer, { "aria-hidden" => "true" }))
        end
        [ expander, box ]
      end

      def item_icon(node)
        return nil if node.icon.blank?

        icon = node.icon.is_a?(Symbol) || !node.icon.html_safe? ? icon_tag(node.icon.to_sym, nil, class: "size-4") : node.icon
        element_tag(:span, icon, **element_attributes(:item_icon))
      end

      def item_body(node)
        label = if @label_block
                  helpers.capture(node.raw, &@label_block)
        else
                  safe_join([ element_tag(:span, node.label, **element_attributes(:item_label)),
                              (element_tag(:span, node.description, **element_attributes(:item_description)) if node.description) ].compact)
        end
        element_tag(:span, safe_join([ label, item_path(node) ].compact), **element_attributes(:item_body))
      end

      # The ancestors under a deep search's hit: "Name" alone is ambiguous.
      def item_path(node)
        ancestors = tree.path(node.value)[0...-1]
        return nil if ancestors.empty?

        parts = ancestors.each_with_index.flat_map do |ancestor, index|
          step = element_tag(:span, ancestor.label, **element_attributes(:item_path_part))
          index.zero? ? [ step ] : [ element_tag(:span, say(:path_separator), "aria-hidden" => "true"), step ]
        end
        element_tag(:span, safe_join(parts), **element_attributes(:item_path))
      end

      # What the markup cannot say: a branch's count, the chosen under it,
      # that it opens a level.
      def item_details(state)
        return nil unless state[:branch]

        details = [ items_text(state[:count]) ]
        details << say(:selected_count, count: state[:chosen_below]) if multiple && state[:chosen_below].positive?
        details << say(:branch) unless tree_mode?
        element_tag(:span, details.map { ", #{_1}" }.join, **element_attributes(:item_details, { "class" => "sr-only" }))
      end

      def trailing(state)
        return [] unless state[:branch]

        count = count_tag(state, tree_mode? ? :item_tree_count : :item_count)
        return [ count ] if tree_mode?

        chevron = affordance(:chevron, :"chevron-right", :chevron_icon, "reui-cascader-item-chevron",
                             hover: state[:selectable])
        [ element_tag(:span, safe_join([ count, chevron ].compact), **element_attributes(:item_trailing, { "aria-hidden" => "true" })) ]
      end

      def count_tag(state, part)
        chosen = multiple && state[:chosen_below].positive?
        number = chosen ? state[:chosen_below] : state[:count]
        own = { "data-slot" => "reui-cascader-item-count" }
        own["data-selected-count"] = "" if chosen
        own["aria-hidden"] = "true" if tree_mode?
        own["hidden"] = true unless number.positive?
        element_tag(:span, number.to_s, **element_attributes(part, own))
      end

      # The chevron or expander box: the arrow, and where a url: loads levels
      # a spinner while the branch's level loads and a retry mark when it
      # failed, one shown by data-state.
      def affordance(part, icon, icon_part, slot, hover:)
        icons = [ icon_tag(icon, icon_part) ]
        icons += [ icon_tag(:"loader-circle", :spinner_icon), icon_tag(:"rotate-cw", :retry_icon) ] if url.present? || level
        classes = classnames(css(:affordance), css(part), (css(:affordance_hover) if hover))
        element_tag(:span, safe_join(icons), "data-slot" => slot, "data-state" => "idle", "aria-hidden" => "true",
                                             "class" => classes)
      end

      def item_indicator(state)
        return nil unless state[:selectable] && !(tree_mode? && multiple) && (indicator || multiple)

        mark = multiple ? checkbox : icon_tag(:check, :check)
        element_tag(:span, mark, **element_attributes(multiple ? :indicator_multiple : :indicator,
                                                      { "data-slot" => "reui-cascader-item-indicator" }))
      end

      def checkbox
        element_tag(:span, safe_join([ (icon_tag(:minus, :dash) if cascade), icon_tag(:check, :tick) ].compact),
                    **element_attributes(:checkbox, { "data-slot" => "reui-cascader-item-checkbox" }))
      end

      def next_option_id
        return nil if level

        "#{stem}-option-#{@option_count = @option_count.to_i + 1}"
      end

      # A url: answer: the level's rows, and a Load more row when there are
      # more pages, in a template the controller reads.
      def level_template
        own = { "data-slot" => "reui-cascader-level", "data-parent" => level.to_s, "data-cursor" => cursor.to_s }
        own["data-next-cursor"] = next_cursor if next_cursor.present?
        html = content.presence || rows
        html = safe_join([ html, more_row ]) if next_cursor.present?
        element_tag(:template, html, **own)
      end

      # The row that asks for the next page of a level.
      def more_row
        attrs = { "role" => tree_mode? ? "treeitem" : "option", "aria-selected" => "false", "data-more" => "",
                  "data-parent" => level.to_s, "data-cursor" => next_cursor, "data-state" => "idle",
                  "data-slot" => "reui-cascader-item", "class" => css(:more) }
        attrs["aria-level"] = "1" if tree_mode?
        body = [ icon_tag(:"loader-circle", :more_spinner), element_tag(:span, say(:load_more), **element_attributes(:more_text)),
                 element_tag(:span, say(:loading_more), **element_attributes(:more_loading)),
                 element_tag(:span, say(:error), **element_attributes(:more_error)),
                 element_tag(:span, say(:retry), **element_attributes(:more_retry)) ]
        element_tag(:div, safe_join(body), **attrs)
      end

      # The trail at load: the levels from the top, folded as it asks.
      def crumbs(max_segments, collapse, interactive)
        nodes = current_path.map { tree[_1] }
        segments = fold(nodes, max_segments, collapse)
        pieces = segments.each_with_index.flat_map do |segment, index|
          step = if segment.is_a?(Array)
                   element_tag(:span, "…", "title" => segment.map(&:label).join(" #{say(:path_separator)} "),
                                           "class" => css(:crumb_ellipsis), "data-slot" => "reui-cascader-crumb")
          elsif segment == nodes.last || !interactive
                   crumb_current(segment, segment == nodes.last)
          else
                   element_tag(:button, segment.label, "type" => "button", "data-depth" => (nodes.index(segment) + 1).to_s,
                                                       "class" => css(:crumb), "data-slot" => "reui-cascader-crumb")
          end
          index.zero? ? [ step ] : [ icon_tag(:"chevron-right", :crumb_separator), step ]
        end
        safe_join(pieces)
      end

      def crumb_current(node, current)
        own = { "class" => current ? css(:crumb_current) : "max-w-32 truncate", "data-slot" => "reui-cascader-crumb" }
        own["aria-current"] = "page" if current
        element_tag(:span, node.label, **own)
      end

      # A path folded to max_segments: an Array stands for the hidden steps.
      def fold(nodes, max_segments, collapse)
        return nodes if collapse == :none || max_segments <= 0 || nodes.size <= max_segments
        return [ nodes.first(nodes.size - max_segments), *nodes.last(max_segments) ] if collapse == :start

        tail = nodes.last(max_segments - 1)
        hidden = nodes[1...(nodes.size - tail.size)]
        hidden.empty? ? nodes : [ nodes.first, hidden, *tail ]
      end

      # The value's markup at load.
      def value_markup(settings)
        return element_tag(:span, settings[:placeholder], **element_attributes(:value_placeholder)) if selected_values.empty?
        return say(:selected_count, count: selected_values.size) if settings[:display] == :count ||
                                                                    (multiple && selected_values.size > 1 && settings[:display] != :list)
        return value_list(settings) if settings[:display] == :list

        chain = tree.path(selected_values.first)
        chain = [ Tree::Node.new(value: selected_values.first, label: selected_values.first, icon: nil, description: nil,
                                 children: [], disabled: false, count: nil, keywords: [], has_children: false, raw: {}) ] if chain.empty?
        leaf = chain.last
        segments = settings[:display] == :leaf ? [ leaf ] : fold(chain, settings[:max_segments], settings[:collapse])
        icon = settings[:show_icon] && leaf.icon.present? ? element_tag(:span, item_icon_markup(leaf), **element_attributes(:value_icon)) : nil
        pieces = segments.each_with_index.flat_map do |segment, index|
          step = if segment.is_a?(Array)
                   element_tag(:span, "…", "title" => segment.map(&:label).join(" #{say(:path_separator)} "), "class" => css(:value_ellipsis))
          else
                   element_tag(:span, segment.label, "class" => css(index == segments.size - 1 ? :value_segment : :value_segment_muted))
          end
          index.zero? ? [ step ] : [ icon_tag(:"chevron-right", :value_separator), step ]
        end
        safe_join([ icon, *pieces ].compact)
      end

      # The names a :list value shows, and the number of chosen leaves.
      def value_list(settings)
        names = shown_names(settings[:strategy]).map { tree[_1]&.label || _1 }
        leaves = selected_values.count { |entry| (node = tree[entry]).nil? || !tree.branch?(node) }
        words = settings[:count]
        count = if words
                  text = (leaves == 1 ? words["one"] : words["other"]).to_s.gsub("%{count}", leaves.to_s)
                  element_tag(:span, "· #{text}", **element_attributes(:value_count))
        end
        element_tag(:span, safe_join([ element_tag(:span, names.join(", "), **element_attributes(:value_names)), count ].compact),
                    **element_attributes(:value_list))
      end

      def shown_names(strategy)
        case strategy
        when :parent then selected_values.reject { |entry| (node = tree[entry]) && selected_set.include?(tree.parent_value(node)) }
        when :child then selected_values.reject { |entry| selected_values.any? { |other| tree[other] && tree.parent_value(tree[other]) == entry } }
        else selected_values
        end
      end

      def item_icon_markup(node)
        node.icon.is_a?(Symbol) || !node.icon.html_safe? ? icon_tag(node.icon.to_sym, nil, class: "size-4") : node.icon
      end

      # The pieces the controller builds the value and the trail from, each
      # carrying its classes.
      def templates
        pieces = [
          element_tag(:span, "", "data-template" => "placeholder", "class" => css(:value_placeholder)),
          element_tag(:span, "", "data-template" => "segment", "class" => css(:value_segment)),
          element_tag(:span, "", "data-template" => "segment-muted", "class" => css(:value_segment_muted)),
          element_tag(:span, "…", "data-template" => "ellipsis", "class" => css(:value_ellipsis)),
          element_tag(:span, "", "data-template" => "icon", "class" => css(:value_icon)),
          element_tag(:span, icon_tag(:"chevron-right", :value_separator), "data-template" => "separator"),
          value_list_template,
          element_tag(:button, "", "type" => "button", "data-template" => "crumb", "class" => css(:crumb),
                                   "data-slot" => "reui-cascader-crumb"),
          element_tag(:span, "", "data-template" => "crumb-current", "aria-current" => "page", "class" => css(:crumb_current),
                                 "data-slot" => "reui-cascader-crumb"),
          element_tag(:span, "…", "data-template" => "crumb-ellipsis", "class" => css(:crumb_ellipsis),
                                  "data-slot" => "reui-cascader-crumb"),
          element_tag(:span, icon_tag(:"chevron-right", :crumb_separator), "data-template" => "crumb-separator")
        ]
        element_tag(:template, safe_join(pieces), **element_attributes(:templates))
      end

      def value_list_template
        element_tag(:span, safe_join([ element_tag(:span, "", "data-template-part" => "names", "class" => css(:value_names)),
                                       element_tag(:span, "", "data-template-part" => "count", "class" => css(:value_count)) ]),
                    "data-template" => "list", "class" => css(:value_list))
      end

      def icon_tag(name, part, **options)
        classes = [ (css(part) if part), options.delete(:class) ].compact.join(" ").presence
        render(Poetry::Ui::Icon::Component.new(name: name, class: classes, **options))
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

      def mode_known
        errors.add(:mode, "is one of #{self.class.modes.join(", ")}") unless self.class.modes.include?(mode.to_sym)
      end

      def max_positive
        errors.add(:max, "must be 1 or more") if max && max < 1
      end
    end
  end
end
