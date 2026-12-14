# frozen_string_literal: true

module Community
  module AstryxComponentMoreMenu
    # An overflow menu: an icon-only button with three dots that opens a
    # list of actions, named "More options" and showing that name in a
    # tooltip.
    #
    # The block receives Poetry's dropdown menu builder, so every row it
    # supports works: with_item (href:, variant: :destructive, disabled:),
    # with_separator, with_group with a with_label, with_checkbox_item and
    # with_sub. The panel wears the dropdown menu restyle and the tooltip
    # its own. The panel's rows take the button's size, as the original's
    # menu does (size: :sm gives the small rows, :lg the large ones), and
    # content_class: joins the host's classes to the panel's.
    #
    # The button is the menu's trigger. The tooltip's trigger is the span
    # round it, because Poetry's menu and tooltip each find their trigger by
    # its own data-slot, which one element cannot carry twice. The
    # tooltip opens on hover and on keyboard focus, never while the menu is
    # open, and not for the focus a mouse press gives the button.
    #
    # Adapted from Astryx's MoreMenu (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/MoreMenu/
    # (MoreMenu.tsx) over DropdownMenu/DropdownMenu.tsx at v0.7.22. Its
    # bottom-sheet presentation and its controlled open state are not ported.
    #
    # @example Actions with a rule before the last
    #   <%= astryx_component_more_menu do |menu| %>
    #     <% menu.with_item { "Edit" } %>
    #     <% menu.with_item { "Duplicate" } %>
    #     <% menu.with_separator %>
    #     <% menu.with_item(variant: :destructive) { "Delete" } %>
    #   <% end %>
    # @example A secondary button of its own name and size
    #   <%= astryx_component_more_menu(label: "Document actions", variant: :secondary, size: :sm) do |menu| %>
    #     <% menu.with_item(href: document_path(@document)) { "Open" } %>
    #   <% end %>
    # @example A small menu with a sub-menu, its flyout given the panel's classes
    #   <%= astryx_component_more_menu(label: "Conversation options", size: :sm) do |menu| %>
    #     <% menu.with_item { "Rename" } %>
    #     <% menu.with_sub(content_class: "astryx-component-dropdown-menu astryx-component-dropdown-menu-sm") do |sub| %>
    #       <% sub.with_trigger { "Move to" } %>
    #       <% sub.with_item { "Archive" } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_more_menu

      VARIANTS = %i[default secondary ghost destructive].freeze
      # The original's button sizes as the icon-only sizes of Poetry's button.
      SIZES = { sm: :"icon-sm", md: :icon, lg: :"icon-lg" }.freeze
      # The dropdown menu restyle's panel classes for each size: the
      # original's menu takes its button's size for its rows.
      PANEL_CLASSES = {
        sm: "astryx-component-dropdown-menu astryx-component-dropdown-menu-sm",
        md: "astryx-component-dropdown-menu",
        lg: "astryx-component-dropdown-menu astryx-component-dropdown-menu-lg"
      }.freeze
      # The tooltip's own pointer and focus actions, which the controller
      # answers instead.
      GATED = /\A(pointermove|focus|blur)->poetry--core--tooltip#/

      AGENT_RULES = [
        "Build the rows in the block with menu.with_item { \"Edit\" }, menu.with_separator and menu.with_group.",
        "The button is icon-only: give it a label: that names the menu (\"Document actions\"), not \"Menu\".",
        "Do not nest it in a <p>: the tooltip's root is a div."
      ].freeze

      use_stimulus do
        on :wrapper do
          controller(:"community--astryx-component-more-menu") do
            register
            action :pointer_move, on: :pointermove
            action :focus_in, on: :focusin
          end
        end
      end

      option :label, :string, doc: "The button's name and its tooltip; \"More options\" when blank."
      option :variant, :symbol, default: :ghost, doc: "The button's look: :default, :secondary, :ghost or :destructive."
      option :size, :symbol, default: :md,
                             doc: "The button's size, :sm (28px), :md (32px) or :lg (36px), square; the menu's rows " \
                                  "take the same size."
      option :icon, ActiveModel::Type::Value.new, doc: "A Lucide name or markup drawn in place of the three dots."
      option :disabled, :boolean, default: false, doc: "Dims the button to half; it opens nothing."
      option :side, :symbol, default: :bottom, doc: "The side of the button the menu opens on: :top, :right, :bottom or :left."
      option :align, :symbol, default: :start, doc: "The menu's edge against the button: :start, :center or :end."
      option :open, :boolean, default: false, doc: "Renders the menu already open."
      option :modal, :boolean, default: true,
                              doc: "While the menu is open, pointer interaction outside it is blocked; false keeps the page live."
      option :content_class, :string, doc: "Classes joined to the menu panel's own (the dropdown menu restyle's and its size's)."

      validates :variant, inclusion: { in: VARIANTS }
      validates :size, inclusion: { in: SIZES.keys }

      # Keeps the block, which builds the menu's rows, for #call.
      # @api private
      def render_in(view_context, **, &block)
        @menu_block = block
        super
      end

      # The tooltip round the menu.
      # @api private
      def call
        raise ArgumentError, "astryx_component_more_menu needs a block of rows: menu.with_item { ... }" unless @menu_block

        tip = Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200, class: "contents",
                                                 content_class: "astryx-component-tooltip")
        render(tip) do |bubble|
          bubble.with_trigger(compose: true) { |wiring| element_tag(:span, menu, **wrapper_attributes(wiring)) }
          name
        end
      end

      private

      def name = label.presence || t("community.astryx_component_more_menu.label", default: "More options")

      # The span the tooltip finds as its trigger: its wiring with the pointer
      # and focus openers handed to the controller, which also closes it as
      # focus leaves the button (focusout, since the focus is the button's).
      def wrapper_attributes(wiring)
        tip = flat(wiring)
        tip["data-action"] = [ tip["data-action"].to_s.split.grep_v(GATED), "focusout->poetry--core--tooltip#blurClose" ].join(" ")
        Poetry::Core::HTML::Attributes.merged(tip, stimulus_attributes_for(:wrapper), { "class" => css })
      end

      # The menu: Poetry's dropdown on the composed three-dot button, its
      # panel in the restyle at the button's size with the host's classes.
      def menu
        panel = [ PANEL_CLASSES.fetch(size), content_class.presence ].compact.join(" ")
        dropdown = Poetry::Ui::DropdownMenu::Component.new(side:, align:, open:, modal:, class: "contents",
                                                           content_class: panel)
        render(dropdown) do |built|
          built.with_trigger(compose: true) { |wiring| trigger(wiring) }
          capture(built, &@menu_block)
          nil
        end
      end

      def trigger(wiring)
        button = Poetry::Ui::Button::Component.new(variant:, size: SIZES.fetch(size),
                                                   label: name, disabled:, **flat(wiring).symbolize_keys)
        render(button) { render(Poetry::Ui::Icon::Component.new(name: icon.presence || :ellipsis)) }
      end

      def flat(wiring)
        data = wiring.fetch(:data, {}).transform_keys { "data-#{_1}" }
        wiring.except(:data).transform_keys(&:to_s).merge(data)
      end
    end
  end
end
