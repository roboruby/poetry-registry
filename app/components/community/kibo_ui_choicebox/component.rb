# frozen_string_literal: true

module Community
  module KiboUiChoicebox
    # A set of choice cards: Poetry's radio group in its card variant, each
    # card a bordered label holding a title (with an optional muted subtitle
    # after it), a description and the radio at its end. The whole card
    # chooses its radio, the chosen card takes the theme's chosen look, and
    # the group keeps Poetry's one Tab stop, arrow keys and native radios, so
    # a form posts the chosen value under name:.
    #
    # Adapted from Kibo UI's choicebox (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original's
    # Choicebox, ChoiceboxItem and its title, subtitle, description and
    # indicator parts are one component here: each entry of items: is one
    # card. Choosing a card dispatches Poetry's own radio group events;
    # nothing is added.
    #
    # @example Two cards with subtitles, the first chosen
    #   <%= kibo_ui_choicebox(name: "plan", value: "1", label: "Plan", items: [
    #         { value: "1", title: "Option 1", subtitle: "(the first option)", description: "This is the first option" },
    #         { value: "2", title: "Option 2", subtitle: "(the second option)", description: "This is the second option" }
    #       ]) %>
    # @example The cards side by side
    #   <%= kibo_ui_choicebox(name: "plan", value: "1", label: "Plan", class: "grid-cols-2", items: [
    #         { value: "1", title: "Option 1", description: "This is the first option" },
    #         { value: "2", title: "Option 2", description: "This is the second option" }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_choicebox

      AGENT_RULES = [
        "items: is a list of { value:, title:, subtitle:, description:, disabled: } hashes, one card each; " \
        "value: is what the form posts under name:, subtitle: is the muted text after the title.",
        "Name the group with label:. Side by side is a class on the root, such as class: \"grid-cols-2\".",
        "It is Poetry's radio group: arrow keys move the choice, the group is one Tab stop, and a choice fires " \
        "the radio group's own change event."
      ].freeze

      option :items, ActiveModel::Type::Value.new,
             doc: "The cards, a list of { value:, title:, subtitle:, description:, disabled: } hashes: value: is " \
                  "what the form posts, title: the card's heading, subtitle: muted text after it, description: " \
                  "the muted line under it, disabled: true keeps the card from being chosen."
      option :name, :string, required: true, doc: "The form field name the chosen value posts under."
      option :value, :string, doc: "The chosen card's value; none is chosen when blank."
      option :label, :string, default: "Choices", doc: "The group's accessible name."
      option :disabled, :boolean, default: false, doc: "Disables every card."

      part "kibo-ui-choicebox", "Poetry's radio group, the cards stacked full width",
           states: { "data-disabled" => "disabled: is set" }
      part "kibo-ui-choicebox-subtitle", "The muted, smaller text after a card's title"

      # Raises without cards.
      # @api private
      def before_render
        raise ArgumentError, "KiboUiChoicebox items: must hold at least one card" if entries.empty?
      end

      private

      # The cards as hashes with string values.
      def entries
        @entries ||= Array(items).map do |item|
          item = item.to_h.symbolize_keys
          item.merge(value: item[:value].to_s, title: item[:title].presence || item[:value].to_s)
        end
      end

      # The composed radio group, wearing this component's root markup.
      def group
        Poetry::Ui::RadioGroup::Component.new({ name:, value:, label:, disabled: }.merge(root_attributes.except("data-component")))
      end

      # A card's title, then its subtitle when it has one.
      def card_label(entry)
        return entry[:title] if entry[:subtitle].blank?

        safe_join([ entry[:title], element_tag(:span, entry[:subtitle], **element_attributes(:subtitle)) ], " ")
      end
    end
  end
end
