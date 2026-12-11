# frozen_string_literal: true

module Community
  module AstryxComponentSelectableCardGroup
    # A set of selectable cards with the semantics of its selection: the
    # field item's label and description round a role="radiogroup" (one
    # choice, the default) or a role="group" (type: :multiple) that lays
    # its cards out in a row 12px apart that wraps, or in a column
    # (orientation: :vertical).
    #
    # The block takes the group: group.card(value:, label:, ...) { content }
    # renders one astryx_component_selectable_card, its input a radio for
    # one choice or a checkbox for several, with the group's name, its
    # selection read from value: and the group's disabled state; the card's
    # other options (variant:, elevation:, padding:, a width class, an id)
    # pass through. One choice is native radios sharing one name, so the
    # arrows, the single Tab stop and the form post are the browser's: the
    # chosen card posts its value under name:, and nothing posts while none
    # is chosen. Several post name[] after a blank name[], one entry for
    # each card that is on.
    #
    # disabled: dims every card; the cards stay focusable through
    # aria-disabled, refuse every change and post nothing (a card's own
    # disabled: does the same for that card). A disabled radio that is
    # chosen would still post, so it leaves the form (form=""): every radio
    # of a disabled group, so they stay one native group, and a disabled
    # card's chosen radio in an enabled one. Each choice dispatches
    # community--astryx-component-selectable-card-group:change with
    # { value }: the chosen value, or for several the values that are on,
    # the newest choice last.
    #
    # Adapted from Astryx's SelectableCardGroup (MIT, Copyright (c) 2026
    # Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/SelectableCardGroup/SelectableCardGroup.tsx, the
    # card's side of it in SelectableCard/SelectableCard.tsx and
    # selectableCardInput.ts, and utils/radioGroupTabStop.ts at v0.7.22.
    # The original's radios always leave the form and the chosen one posts
    # through a hidden input; here the enabled radios post themselves.
    #
    # @example A plan picker that posts the chosen plan
    #   <%= astryx_component_selectable_card_group(label: "Plan", description: "Billed monthly.", name: "plan", value: "pro") do |group| %>
    #     <%= group.card(value: "basic", label: "Basic", class: "w-45") do %>
    #       <strong>Basic</strong> $9 a month
    #     <% end %>
    #     <%= group.card(value: "pro", label: "Pro", class: "w-45") do %>
    #       <strong>Pro</strong> $29 a month
    #     <% end %>
    #   <% end %>
    # @example Add-ons, several on at once, posted as addons[]
    #   <%= astryx_component_selectable_card_group(label: "Add-ons", type: :multiple, name: "addons", value: %w[backups]) do |group| %>
    #     <%= group.card(value: "storage", label: "Extra storage", class: "w-40") { "Extra storage" } %>
    #     <%= group.card(value: "backups", label: "Daily backups", class: "w-40") { "Daily backups" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_selectable_card_group

      TYPES = %i[single multiple].freeze
      ORIENTATIONS = %i[horizontal vertical].freeze
      # What the group sets on each card; a card call may not.
      OWNED = %i[type name selected].freeze

      AGENT_RULES = [
        "Render the cards in the block with group.card(value:, label:, ...) { content }; every card needs value: and a label: naming its option.",
        "value: is the chosen value (one choice) or the array of chosen values (type: :multiple); leave it out for none.",
        "Give the group name: to post it: one choice posts the value under name, several post name[].",
        "The whole card is the radio or checkbox: never put buttons or links in a card's content.",
        "Listen for community--astryx-component-selectable-card-group:change (detail: { value }) to follow the choice."
      ].freeze

      requires_content "the cards: group.card(value: ..., label: ...) { content } for each"

      use_stimulus do
        on :root do
          controller :"community--astryx-component-selectable-card-group" do
            register
          end
        end
      end

      option :label, :string, required: true, doc: "The group's label, which names it; always rendered for assistive technology."
      option :id, :string, doc: "The group's DOM id; the label's and description's ids start with it."
      option :name, :string, doc: "The form name: one choice posts its value under it, several post name[]."
      option :type, :symbol, default: :single,
                             doc: "single: a radio group, one value. multiple: a group of checkboxes, any number of values."
      option :value, ActiveModel::Type::Value.new,
             doc: "The chosen value (single), or the array of chosen values (multiple); none leaves every card off."
      option :description, :string, doc: "Help text under the label, which also describes the group."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :disabled, :boolean, default: false,
                                  doc: "Dims every card; they stay focusable through aria-disabled, refuse every change and post nothing."
      option :orientation, :symbol, default: :horizontal, doc: "horizontal wraps the cards in rows 12px apart; vertical stacks them."

      validates :type, inclusion: { in: TYPES }
      validates :orientation, inclusion: { in: ORIENTATIONS }
      validate :value_fits_the_type

      part "astryx-component-selectable-card-group", "The role=radiogroup (single) or role=group (multiple) laying out the cards, " \
                                                     "named by the label and described by the description",
           states: {
             "data-orientation" => { condition: "always", values: ORIENTATIONS.map(&:to_s) },
             "data-type" => { condition: "always", values: TYPES.map(&:to_s) }
           }
      part "astryx-component-selectable-card-group-blank", "Several with name:, the blank name[] posted before the chosen values"

      # Puts form="" on a card's input, so a chosen radio that must not post
      # leaves the form. The card builds its input as its :input part.
      # @api private
      module DetachedInput
        def element_attributes(part = nil, attrs = {}, **)
          attrs = attrs.merge("form" => "") if part == :input
          super
        end
      end

      # The field round the group.
      # @api private
      def call
        render(field) { group }
      end

      # One card: astryx_component_selectable_card with the group's input
      # type, name, selection and disabled state, and the host's content.
      # @param value [String] the value it posts and the key value: chooses it by
      # @param label [String] names the option; the card's input is named by it
      # @param disabled [Boolean] holds and dims this card alone
      # @param options [Hash] the card's other options (variant:, elevation:, padding:) and HTML attributes (class:, id:)
      # @return [ActiveSupport::SafeBuffer] the card
      def card(value:, label:, disabled: false, **options, &block)
        raise ArgumentError, "astryx_component_selectable_card_group card: call it on the group the block yields" unless @rendering

        owned = options.keys.map(&:to_sym) & OWNED
        raise ArgumentError, "astryx_component_selectable_card_group card: the group sets #{owned.join(', ')}" if owned.any?

        card_value = value.to_s
        raise ArgumentError, "astryx_component_selectable_card_group card #{label.inspect} needs value:" if card_value.blank?

        selected = chosen?(card_value)
        held = disabled || self.disabled
        component = Community::AstryxComponentSelectableCard::Component.new(
          label:, type: multiple? ? :checkbox : :radio, name: input_name, value: card_value, selected:, disabled: held, **options
        )
        component.extend(DetachedInput) if !multiple? && (self.disabled || (held && selected))
        render(component, &block)
      end

      # The group's attributes: its role, its name and description, and its
      # states as data.
      def root_attributes
        attrs = { "id" => control_id, "role" => multiple? ? "group" : "radiogroup", "aria-labelledby" => field.label_id,
                  "aria-describedby" => field.control_attributes["aria-describedby"], "aria-disabled" => ("true" if disabled),
                  "data-orientation" => orientation.to_s, "data-type" => type.to_s }
        super(attrs.compact)
      end

      # The group's id, which the label's and description's ids start with.
      def control_id = @control_id ||= id.presence || poetry_instance_id("astryx-component-selectable-card-group")

      private

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id: control_id, label:, label_hidden:, description:, disabled:, group: true
        )
      end

      # The group: the blank name[] of several, and the host's cards.
      def group
        @rendering = true
        ensure_content!
        element_tag(:div, safe_join([ blank_tag, content ].compact), **root_attributes.symbolize_keys)
      end

      # Several cards with a name post a blank name[] first, so a choice of
      # none posts too; a disabled group posts nothing.
      def blank_tag
        return unless multiple? && name.present? && !disabled

        element_tag(:input, **element_attributes(:blank, { "type" => "hidden", "name" => "#{name}[]", "value" => "",
                                                                "autocomplete" => "off" }))
      end

      def multiple? = type.to_sym == :multiple

      def chosen?(card_value)
        multiple? ? Array(value).map(&:to_s).include?(card_value) : value.to_s == card_value
      end

      # The cards' input name: the host's, or one of the group's own so one
      # choice's radios still group natively; several post it as name[].
      def input_name
        base = name.presence || "#{control_id}-choice"
        multiple? ? "#{base}[]" : base
      end

      def value_fits_the_type
        return if value.nil?

        if multiple?
          errors.add(:value, "must be an array of values for type: :multiple") unless value.is_a?(Array)
        elsif value.is_a?(Array) || value.is_a?(Hash)
          errors.add(:value, "must be one value for type: :single")
        end
      end
    end
  end
end
