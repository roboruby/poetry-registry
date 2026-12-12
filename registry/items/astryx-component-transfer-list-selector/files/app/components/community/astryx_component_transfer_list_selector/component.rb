# frozen_string_literal: true

module Community
  module AstryxComponentTransferListSelector
    # A transfer-list field that opens in a selector panel: the complex
    # selector's trigger, labelled outside the panel, opens the transfer
    # list's two panels, Selected then Available. The trigger reads
    # "<count> selected" unless trigger_label: says otherwise (%{count} is
    # the number selected).
    #
    # commit: :immediate (the default) commits each move at once, through
    # the complex selector's choose with close: false: the trigger
    # relabels, the posted value follows and the change event fires, with
    # the panel left open and no footer. commit: :staged keeps
    # the moves as a draft under a footer of Cancel and Apply: Apply commits
    # the draft and closes, Cancel drops it and closes, and closing the
    # panel any other way drops it too.
    #
    # With name: the committed value posts as name[], after a blank name[],
    # in its order. Every commit dispatches
    # community--astryx-component-transfer-list-selector:change with
    # { value }. A block draws a row's content in place of its label and
    # takes the option hash (the original's renderOption).
    #
    # Adapted from Astryx's TransferListSelector (MIT, Copyright (c) 2026
    # Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/TransferList/TransferListSelector.tsx at v0.7.22.
    # Its reorderable rows are not ported.
    #
    # @example Visible fields, committed as they move
    #   <%= astryx_component_transfer_list_selector(id: "fields", name: "fields", label: "Visible fields",
    #                                               options: [ { value: "name", label: "Name" },
    #                                                          { value: "status", label: "Status" },
    #                                                          { value: "owner", label: "Owner" } ],
    #                                               value: %w[name status], trigger_label: "%{count} visible fields",
    #                                               select_all: true, clear: true) %>
    # @example A staged draft the person applies
    #   <%= astryx_component_transfer_list_selector(id: "columns", name: "columns", label: "Visible fields", commit: :staged,
    #                                               options: [ { value: "name", label: "Name", transfer_disabled: true,
    #                                                            disabled_message: "Name must remain visible." },
    #                                                          { value: "owner", label: "Owner" } ],
    #                                               value: %w[name]) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_transfer_list_selector

      IDENTIFIER = "community--astryx-component-transfer-list-selector"
      COMMITS = %i[immediate staged].freeze
      SIZES = %i[sm md lg].freeze
      PLACEMENTS = %i[below above start end].freeze
      WIDTH = "data-astryx-component-transfer-list-selector-width"
      # The panel's own class: its width, no padding and the clip.
      PANEL = "astryx-component-transfer-list-selector-panel"
      # What a width may hold: a length, or a function of lengths (calc,
      # min, max, clamp). Nothing that could end the declaration or the
      # <style> block, quote, escape, or load anything.
      LENGTH = %r{\A[ \w%.,()+*/-]+\z}
      LOADS = /url\s*\(/i

      # The original's English, the default of each lookup.
      ENGLISH = { trigger_label: "%{count} selected", apply: "Apply", cancel: "Cancel" }.freeze

      AGENT_RULES = [
        "options: is the whole catalog, hashes of value:, label:, description:, group:, transfer_disabled:, " \
        "disabled_message:; value: is the selected values in order.",
        "commit: :immediate (the default) commits each move; commit: :staged waits for Apply. Never add your own footer.",
        "Listen for community--astryx-component-transfer-list-selector:change (detail { value }) to act on a commit.",
        "trigger_label: may hold %{count}, the number selected (\"%{count} columns\")."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER, unless: :disabled do
            register
            value :commit, from: :commit_string
            value :value, from: :value_list
            value :name, from: :post_name
            value :trigger_label, from: :label_template
            value :loading
          end
        end
        on(:values) { controller(IDENTIFIER, unless: :disabled) { target :values } }
      end

      option :id, :string, required: true,
                           doc: "The trigger's DOM id: the label's for; the list's ids start with it."
      option :label, :string, required: true, doc: "The field's label outside the panel, which also names the panel and the list."
      option :options, ActiveModel::Type::Value.new,
             doc: "The catalog: hashes of value:, label:, description: (searched, not shown), group:, " \
                  "transfer_disabled: and disabled_message:."
      option :value, ActiveModel::Type::Value.new, doc: "The committed values, in their order (an array)."
      option :name, :string, doc: "The form name: the committed value posts as name[], after a blank name[], in its order."
      option :commit, :symbol, default: :immediate,
                               doc: "immediate commits each move with no footer; staged keeps a draft under Cancel and Apply."
      option :trigger_label, :string, doc: "What the trigger shows, %{count} the number selected (\"%{count} selected\")."
      option :description, :string, doc: "Help text under the label, outside the panel."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required on the trigger."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark."
      option :size, :symbol, default: :md, doc: "The trigger's height: sm 28px, md 32px, lg 36px."
      option :width, ActiveModel::Type::Value.new,
             doc: "The field's and the panel's one width: pixels, or a CSS length (\"min(41rem, calc(100vw - 32px))\")."
      option :placement, :symbol, default: :below, doc: "Where the panel opens: below, above, start or end."
      option :status, :symbol, doc: "error, warning or success, the field's status."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached, doc: "attached, detached or tooltip."
      option :control_class, :string, doc: "Classes on the trigger's box."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the field; the trigger keeps its tab stop and opens nothing, and nothing posts."
      option :loading, :boolean, default: false,
                                 doc: "Busy: a spinner in the trigger, aria-busy on the panel, moves and Apply held."
      option :selected_label, :string, doc: "The Selected panel's heading and name (\"Selected\")."
      option :available_label, :string, doc: "The Available panel's heading and name (\"Available\")."
      option :search, :boolean, default: false, doc: "One search field that filters both panels by label, description and group."
      option :search_label, :string, doc: "The search field's name (\"Search <label>\")."
      option :search_placeholder, :string, doc: "The search field's placeholder (\"Search…\")."
      option :select_all, :boolean, default: false, doc: "Shows Add all, which adds every option that can move."
      option :clear, :boolean, default: false, doc: "Shows Clear, which removes every selected option that can move."
      option :selected_empty_text, :string, doc: "Shown in an empty Selected panel (\"No selected options\")."
      option :available_empty_text, :string, doc: "Shown in an empty Available panel (\"No available options\")."
      option :empty_search_text, ActiveModel::Type::Value.new,
             doc: "Shown in a panel the search empties (\"No results\"); markup the host marks safe renders as it is."
      option :apply_label, :string, doc: "Staged only: the Apply button's words (\"Apply\")."
      option :cancel_label, :string, doc: "Staged only: the Cancel button's words (\"Cancel\")."

      validates :commit, inclusion: { in: COMMITS }
      validates :size, inclusion: { in: SIZES }
      validates :placement, inclusion: { in: PLACEMENTS }

      part "astryx-component-transfer-list-selector", "The field: the complex selector's label, trigger and panel, " \
                                                      "and the posted values; as wide as width:",
           states: {
             "data-commit" => { condition: "always", values: COMMITS.map(&:to_s) },
             WIDTH => "set with width: - the name its <style> block is scoped to"
           }
      part "astryx-component-transfer-list-selector-surface", "The panel's column: the list over the footer; " \
                                                              "aria-busy while loading"
      part "astryx-component-transfer-list-selector-fieldset", "Around the list, scrolling inside the panel's height; " \
                                                               "aria-disabled when disabled",
           states: { "data-busy" => "set when loading: is" }
      part "astryx-component-transfer-list-selector-footer", "Staged only: Cancel and Apply at the end, ruled above"
      part "astryx-component-transfer-list-selector-values", "With name:, the hidden name[] fields, a blank one first"

      # Keeps the block, which draws a row's content and takes the option.
      # @api private
      def render_in(view_context, &block)
        @option_block = block
        super
      end

      # The width's <style> block, the complex selector around the list,
      # and the posted values.
      # @api private
      def call
        element_tag(:div, safe_join([ width_style, selector, values_tag ].compact), **root_attributes)
      end

      # The root's attributes: the commit behaviour and the width's scope.
      def root_attributes
        super({ "data-commit" => commit.to_s, WIDTH => (width_scope if width_value) }.compact)
      end

      # The committed values, in order, as strings.
      # @api private
      def value_list = @value_list ||= Array(value).map(&:to_s).uniq

      # @api private
      def commit_string = commit.to_s

      # The name the value posts under; none while disabled.
      # @api private
      def post_name = disabled ? "" : name.to_s

      # The trigger's words with %{count} left for the controller.
      # @api private
      def label_template = trigger_label.presence || say(:trigger_label, count: "%{count}")

      private

      def staged? = commit.to_sym == :staged

      # The trigger's words for the committed value.
      def trigger_text = label_template.gsub("%{count}", helpers.number_with_delimiter(value_list.size))

      def selector
        options = {
          id:, label:, label_hidden:, description:, label_tooltip:, required:, optional:, size:, placement:,
          status:, status_message:, status_variant:, control_class:, disabled:, loading:,
          value: value_list.join(","), trigger_label: trigger_text, content_class: panel_class
        }
        render(Community::AstryxComponentComplexSelector::Component.new(**options)) { |shell| surface(shell) }
      end

      def panel_class
        [ "astryx-component-popover-padding-0", PANEL, ("#{PANEL}-#{width_scope}" if width_value) ].compact.join(" ")
      end

      # The list over the footer. Busy is not disabled: the fieldset stays
      # enabled so the pressed button keeps focus.
      def surface(shell)
        fieldset_attrs = { "aria-disabled" => ("true" if disabled), "data-busy" => ("true" if loading) }.compact
        fieldset = element_tag(:fieldset, list, **element_attributes(:fieldset, fieldset_attrs))
        attrs = { "aria-busy" => ("true" if loading) }.compact
        element_tag(:div, safe_join([ fieldset, footer(shell) ].compact), **element_attributes(:surface, attrs))
      end

      # The transfer list, its label hidden: the field's label names it.
      def list
        options = {
          id: "#{id}-list", label:, label_hidden: true, options: self.options, value: value_list, disabled:,
          selected_label:, available_label:, search:, search_label:, search_placeholder:, select_all:, clear:,
          selected_empty_text:, available_empty_text:, empty_search_text:, trigger_label: label_template
        }
        render(Community::AstryxComponentTransferList::Component.new(**options), &@option_block)
      end

      # Staged only: a ghost Cancel that closes and a primary Apply that
      # commits the draft, held while disabled or busy.
      def footer(shell)
        return unless staged?

        cancel = render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :sm, **shell.close_attributes)) do
          cancel_label.presence || say(:cancel)
        end
        apply = render(Poetry::Ui::Button::Component.new(size: :sm, disabled:, loading:, **shell.apply_attributes)) do
          apply_label.presence || say(:apply)
        end
        element_tag(:div, safe_join([ cancel, apply ]), **element_attributes(:footer))
      end

      # The blank name[] and one name[] per committed value, in order,
      # outside the panel so they stay in the form while it is open.
      def values_tag
        return if post_name.blank?

        fields = [ "", *value_list ].map do |item|
          element_tag(:input, type: "hidden", name: "#{post_name}[]", value: item, autocomplete: "off")
        end
        element_tag(:span, safe_join(fields), **element_attributes(:values))
      end

      # The width as CSS: a number is pixels, a string as given. A value
      # that is not a length is refused and logged, and the default stays.
      def width_value
        return @width_value if defined?(@width_value)

        @width_value = case width
        when nil then nil
        when Integer then width.negative? ? refuse : "#{width}px"
        when String, Symbol then length?(width.to_s.strip) ? width.to_s.strip : refuse
        else refuse
        end
      end

      # The width's <style> block, scoped to the field and its panel. The
      # value passed LENGTH, so nothing in it can close the element or the
      # rule.
      def width_style
        return unless width_value

        sheet = "[#{WIDTH}=\"#{width_scope}\"], .#{PANEL}-#{width_scope} " \
                "{ --astryx-component-transfer-list-selector-width: #{width_value}; }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- the value is held to LENGTH
      end

      # Named for the width, so two fields with one width share one name.
      def width_scope = @width_scope ||= Digest::SHA256.hexdigest(width_value)[0, 12]

      def length?(value)
        value.match?(LENGTH) && value.match?(/\S/) && !value.match?(LOADS) && balanced?(value)
      end

      def refuse
        Rails.logger.warn("astryx_component_transfer_list_selector refused width: #{width.inspect[0, 80]} " \
                          "(a number of pixels or a CSS length: 480, \"30rem\")")
        nil
      end

      # An open parenthesis would swallow the declarations after it.
      def balanced?(value)
        depth = 0
        value.each_char do |char|
          depth += { "(" => 1, ")" => -1 }.fetch(char, 0)
          return false if depth.negative?
        end
        depth.zero?
      end

      # The page's Content Security Policy nonce for the <style> block: nil
      # where the app sets no policy or the render has no request.
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end

      def say(key, **values)
        t("community.astryx_component_transfer_list_selector.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
