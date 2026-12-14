# frozen_string_literal: true

module Community
  module AstryxComponentCommandPalette
    # A command palette: a search row over the commands it filters, and a
    # footer of key hints (the arrows Navigate, Enter Select, Esc Close),
    # in one 640px panel. The search, the filtering, the highlight carried
    # in the input's aria-activedescendant and the arrow keys are
    # poetry_command's own; this component puts it in Poetry's dialog with
    # the footer under it. The trigger opens the dialog with focus in the
    # search, and Escape, a click outside or picking a command (Enter or a
    # click) closes it with focus back on the trigger. Picking dispatches
    # Poetry's poetry:command:select with the command's value. inline:
    # true draws the same panel in the page with no dialog, as the
    # original's documentation previews do.
    #
    # The original's CommandPaletteInput, List, Item, Group, Empty and
    # Footer are this component's parts: placeholder:, input_label: and
    # with_input_end; list_label:; with_item; with_group; with_empty; and
    # with_footer.
    #
    # Adapted from Astryx's CommandPalette (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/CommandPalette/ at v0.7.22 (CommandPalette.tsx and
    # its Input, List, Item, Group, Empty and Footer), with its English from
    # locales/en.json.
    #
    # A host's own button opens and closes the dialog with no script:
    # <button command="--open" commandfor="<id>-palette">, where id: is the
    # one given to the component (its root takes that id with "-palette"
    # after it). --close and --toggle answer too.
    #
    # @example Opened from a button
    #   <%= astryx_component_command_palette do |palette| %>
    #     <% palette.with_trigger(variant: :secondary) { "Open command palette" } %>
    #     <% palette.with_group(heading: "Navigation") do |group| %>
    #       <% group.with_item(value: "home") { "Home" } %>
    #       <% group.with_item(value: "settings", shortcut: astryx_component_kbd(keys: "mod+,")) { "Settings" } %>
    #     <% end %>
    #   <% end %>
    # @example In the page, with a custom footer
    #   <%= astryx_component_command_palette(inline: true) do |palette| %>
    #     <% palette.with_item(value: "home") { "Home" } %>
    #     <% palette.with_footer { "Pro tip: use ⌘K to open anywhere" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_command_palette

      # Picking a command closes the dialog around it.
      CLOSE_ON_SELECT = "poetry:command:select->poetry--core--dialog#close"

      # The original's English, the default of each lookup.
      ENGLISH = {
        "label" => "Command palette", "input_label" => "Search commands", "placeholder" => "Search…",
        "list_label" => "Commands", "empty" => "No results", "navigate" => "Navigate", "select" => "Select",
        "close" => "Close"
      }.freeze

      AGENT_RULES = [
        "Commands are poetry_command's: palette.with_item(value:) and palette.with_group(heading:) { |group| ... }, " \
        "each value unique; a trailing shortcut goes in shortcut:, not in the label.",
        "Act on a pick by listening for poetry:command:select (detail.value); the palette closes itself.",
        "Open it with palette.with_trigger(...), or from any button with id: set: <button command=\"--open\" commandfor=\"<id>-palette\"> (also --close and --toggle).",
        "inline: true is for documentation previews only."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-command-palette" do
            register
            action :command, on: :command
          end
        end
      end

      # The commands, the zero-results message and the pending row are the
      # embedded palette's; the trigger is the dialog's.
      delegate :with_item, :with_group, :with_empty, :with_loading, to: :command
      delegate :with_trigger, to: :dialog

      renders_one :input_end, doc: "Content at the end of the search row, such as a shortcut's keys."
      renders_one :footer, doc: "The footer's content, in place of the key hints."

      option :inline, :boolean, default: false,
                                doc: "Draws the panel in the page with no dialog (documentation previews)."
      option :open, :boolean, default: false, doc: "Opens the dialog when the page arrives with it."
      option :label, :string, doc: "The dialog's accessible name (\"Command palette\")."
      option :input_label, :string, doc: "The search input's accessible name (\"Search commands\")."
      option :placeholder, :string, doc: "The search input's placeholder (\"Search…\")."
      option :list_label, :string, doc: "The list's accessible name (\"Commands\")."
      option :value, :string, doc: "Seats the first highlight on the command with this value."
      option :filter, :boolean, default: true,
                                doc: "Filters as the person types; false leaves the list to the host's own search."
      option :content_class, :string, doc: "Classes for the panel, such as a width (w-120) or a max height."
      option :id, :string, doc: "The embedded palette's base id: its input is <id>-input and its list <id>-list, and its root <id>-palette, which a button's commandfor names with command \"--open\", \"--close\" or \"--toggle\"."

      part "astryx-component-command-palette", "The palette's root, around the trigger and the dialog or the panel"
      part "astryx-component-command-palette-panel", "The inline panel; in a dialog the panel is the dialog itself"
      part "astryx-component-command-palette-body", "The column inside the panel: the palette over the footer"
      part "astryx-component-command-palette-input-end", "The content at the end of the search row"
      part "astryx-component-command-palette-footer", "The footer row under the list"
      part "astryx-component-command-palette-hint", "One key hint of the default footer: its keys and its word"

      # The embedded palette, which the delegated slots fill.
      # @api private
      def command
        @command ||= begin
          options = { filter:, value:, placeholder: placeholder.presence || say("placeholder"),
                      list_label: list_label.presence || say("list_label"),
                      "aria-label": input_label.presence || say("input_label") }
          options[:id] = id if id.present?
          Poetry::Ui::Command::Component.new(**options)
        end
      end

      # Poetry's dialog, with no close button: Escape, a click outside and
      # a pick close it.
      # @api private
      def dialog
        @dialog ||= Poetry::Ui::Dialog::Component.new(open:, show_close_button: false, content_class: panel_class)
      end

      # The palette after the host's block has filled it: the default
      # zero-results message unless the host gave one, and the end of the
      # search row.
      # @api private
      def prepared_command
        content
        command.with_empty_content(say("empty")) unless command.empty?
        command.input_trailing = -> { input_end_part } if input_end?
        command
      end

      # The dialog, named for assistive technology by its hidden title.
      # @api private
      def prepared_dialog
        dialog.with_title_content(label.presence || say("label"))
        dialog
      end

      # The root's attributes: its id, which a host's command names.
      # @api private
      def root_attributes
        own = {}
        own["id"] = "#{id}-palette" if id.present? && !inline
        super(own)
      end

      # The column inside the panel, closing the dialog on a pick.
      # @api private
      def body_attributes
        element_attributes(:body, inline ? {} : { "data-action" => CLOSE_ON_SELECT })
      end

      # The inline panel.
      # @api private
      def panel_attributes = element_attributes(:panel, { "class" => panel_class })

      # The footer: the host's content, or the three key hints.
      # @api private
      def footer_part
        hints = footer? ? footer.to_s : safe_join([ hint(%w[up down], "navigate"), hint(%w[enter], "select"), hint(%w[escape], "close") ])
        element_tag(:div, hints, **element_attributes(:footer))
      end

      private

      def panel_class = [ css(:panel), content_class ].compact_blank.join(" ")

      def input_end_part = element_tag(:span, input_end, **element_attributes(:input_end))

      # One hint: a Kbd for each key, then its word.
      def hint(keys, word)
        keycaps = keys.map { |key| render(Community::AstryxComponentKbd::Component.new(keys: key)) }
        element_tag(:span, safe_join([ *keycaps, say(word) ]), **element_attributes(:hint))
      end

      def say(key) = I18n.t("community.astryx_component_command_palette.#{key}", default: ENGLISH.fetch(key))
    end
  end
end
