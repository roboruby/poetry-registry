# frozen_string_literal: true

module Community
  module KiboUiDeck
    # A stack of cards swiped away one at a time. The server renders the
    # card at index: on top and up to stack_size: cards in all, each one
    # beneath smaller by scale: and 4px lower; the cards before the index are
    # gone. In the browser the top card drags sideways, growing a little,
    # tilting with its offset and fading near the end of its travel. Let go
    # more than threshold: pixels from where the drag started, it flies off
    # that side and the next card rises to the top; short of that, it springs
    # home. ArrowLeft and ArrowRight on the focused deck swipe it too. Once
    # every card is gone, the with_empty content shows beneath.
    #
    # Each swipe dispatches community--kibo-ui-deck:swipe with
    # { index, direction } at once, and community--kibo-ui-deck:change with
    # { index } when the next card is on top. A script that writes
    # data-community--kibo-ui-deck-index-value plays the top card's exit
    # toward index_change_direction: and then shows that index, with no
    # event. A button on the page that names the deck's id with
    # data-kibo-ui-deck-for is its next control (toward its
    # data-kibo-ui-deck-direction) and is disabled once no card is left; an
    # element naming it with data-kibo-ui-deck-show="index" or "direction"
    # shows that value.
    #
    # Adapted from Kibo UI's deck (MIT, Copyright (c) 2023 — Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original's
    # Deck, DeckCards, DeckItem and DeckEmpty are one component here:
    # DeckCards' props are its options, each DeckItem a with_item and
    # DeckEmpty its with_empty.
    #
    # @example A square deck of five cards, the empty state beneath
    #   <%= kibo_ui_deck(label: "Photos", class: "mx-auto aspect-square w-40") do |deck| %>
    #     <% photos.each do |photo| %>
    #       <% deck.with_item(class: "p-0") { image_tag(photo.url, alt: photo.title, draggable: false, class: "size-full rounded-lg object-cover") } %>
    #     <% end %>
    #     <% deck.with_empty %>
    #   <% end %>
    # @example Next buttons on the page, and the index shown beside them
    #   <%= kibo_ui_deck(id: "deck", class: "mx-auto aspect-square w-40") do |deck| %>
    #     <% cards.each { |card| deck.with_item { card.title } } %>
    #     <% deck.with_empty { "That's all of them" } %>
    #   <% end %>
    #   <p>Current index: <span data-kibo-ui-deck-for="deck" data-kibo-ui-deck-show="index">0</span></p>
    #   <%= poetry_button(variant: :outline, "data-kibo-ui-deck-for": "deck", "data-kibo-ui-deck-direction": "right") { "Next" } %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_deck

      DIRECTIONS = %i[left right].freeze

      AGENT_RULES = [
        "Each with_item is one card, the first on top; its options (class:, data:) go on the card's surface. " \
        "with_empty (no block for \"No more cards\") shows once every card is gone.",
        "Size the deck with class: (a width and a height, or a width and an aspect); the cards fill it. " \
        "cards_class: sizes the box the cards share when the deck is given only a width.",
        "Listen for community--kibo-ui-deck:swipe (detail { index, direction }) to record a choice and " \
        "community--kibo-ui-deck:change (detail { index }) for the card now on top.",
        "Buttons that move the deck carry data-kibo-ui-deck-for: the deck's id, and data-kibo-ui-deck-direction: " \
        "left or right; give the deck an id: for them."
      ].freeze

      renders_many :items,
                   doc: "One card, the first on top. The block is the card's content; options (class:, data:) go on " \
                        "the card's surface, a bordered card centring what it holds.",
                   renders: lambda { |**options, &block|
                     raise ArgumentError, "with_item requires a content block (the card)" unless block

                     cards << Card.new(options:, block:)
                     nil
                   }
      renders_one :empty,
                  doc: "What shows beneath the cards once every one is gone: a dashed box holding the block, or " \
                       "\"No more cards\" without one. Options (class:) go on the box.",
                  renders: lambda { |**options, &block|
                    @empty_card = Card.new(options:, block:)
                    nil
                  }

      use_stimulus do
        on :root do
          controller :"community--kibo-ui-deck" do
            register
            value :index, from: :current_index
            value :threshold
            value :stack_size
            value :scale
            value :perspective
            value :animate, from: :animate_on_index_change
            value :direction, from: :index_change_direction
            action :key, on: :keydown
          end
        end
        on :cards do
          controller(:"community--kibo-ui-deck") { target :cards }
        end
        on :card do
          controller(:"community--kibo-ui-deck") { target :card }
        end
        on :empty do
          controller(:"community--kibo-ui-deck") { target :empty }
        end
      end

      option :label, :string, doc: "The deck's accessible name; \"Cards\" when blank."
      option :index, :integer, default: 0,
                               doc: "The card on top, counting from 0; the number of cards (or more) renders the " \
                                    "empty deck."
      option :threshold, :integer, default: 150,
                                   doc: "Pixels of pointer travel past which a released card is swiped away."
      option :stack_size, :integer, default: 3, doc: "How many cards show, the top one included (1 to 10)."
      option :scale, :float, default: 0.05, doc: "How much smaller each card beneath is than the one above it."
      option :perspective, :integer, default: 1000, doc: "The cards' perspective, in pixels."
      option :animate_on_index_change, :boolean, default: true,
                                                 doc: "Whether an index set from outside plays the top card's exit first."
      option :index_change_direction, :symbol, default: :left,
                                               doc: "Which way that exit goes: :left or :right."
      option :cards_class, :string,
             doc: "Classes for the box the cards share, such as aspect-[4/5] for a deck given only a width."

      validates :threshold, numericality: { greater_than: 0 }
      validates :stack_size, numericality: { in: 1..10 }
      validates :scale, numericality: { in: 0..1 }
      validates :index_change_direction, inclusion: { in: DIRECTIONS }

      part "kibo-ui-deck", "The focusable group the cards stack in; ArrowLeft and ArrowRight swipe the top card",
           states: { "data-empty" => "every card has been swiped away" },
           vars: { "--kibo-ui-deck-step" => "scale:, the step between one card and the next",
                   "--kibo-ui-deck-fade" => "how far past the threshold the dragged card fades out, in pixels" }
      part "kibo-ui-deck-cards", "The box the cards share", vars: { "--kibo-ui-deck-perspective" => "perspective:" }
      part "kibo-ui-deck-card", "One card's place in the stack, the element a drag moves",
           states: { "data-top" => "the card on top, the one that takes the pointer",
                     "data-depth" => "its place beneath the top card, 0 on top",
                     "data-dragging" => "the card is being dragged",
                     "data-leaving" => { condition: "it is flying off, which way", values: %w[left right] },
                     "data-rising" => "the card beneath one that leaves, growing to the top" },
           vars: { "--kibo-ui-deck-x" => "the card's offset in pixels, a number: the tilt and the fade follow it",
                   "--kibo-ui-deck-depth" => "its place beneath the top card" }
      part "kibo-ui-deck-item", "The card's surface, holding with_item's content"
      part "kibo-ui-deck-empty", "The dashed box beneath the cards that shows once every card is gone"

      # Reading a slot runs the block that declares the cards, before the
      # template counts them.
      def before_render
        items?
      end

      # The root: a focusable group named by label:, marked empty when no card is left.
      def root_attributes
        own = { "role" => "group", "tabindex" => "0", "aria-label" => deck_label,
                "aria-roledescription" => t("community.kibo_ui_deck.role", default: "card deck"),
                "aria-keyshortcuts" => "ArrowLeft ArrowRight" }
        own["data-empty"] = "" if done?
        super(own)
      end

      private

      Card = Data.define(:options, :block)

      def cards
        @cards ||= []
      end

      def deck_label = label.presence || t("community.kibo_ui_deck.label", default: "Cards")

      def current_index = index.to_i.clamp(0, cards.size)

      def done? = current_index >= cards.size

      def cards_attributes = element_attributes(:cards, { "class" => css(:cards, class: cards_class) })

      # A card's place: its depth within the stack, the top one marked, the
      # ones beneath hidden from assistive technology, the rest hidden.
      def card_attributes(position)
        depth = position - current_index
        return element_attributes(:card, { "hidden" => true }) unless depth.between?(0, stack_size - 1)

        attrs = { "data-depth" => depth.to_s }
        attrs.merge!(depth.zero? ? { "data-top" => "" } : { "aria-hidden" => "true" })
        element_attributes(:card, attrs)
      end

      def item_attributes(card)
        Poetry::Core::HTML::Attributes.merged(element_attributes(:item), card.options)
      end

      def empty_attributes
        own = element_attributes(:empty, done? ? {} : { "aria-hidden" => "true" })
        Poetry::Core::HTML::Attributes.merged(own, @empty_card.options)
      end

      # The empty box's content: the block, or the original's line.
      def empty_content
        given = capture(&@empty_card.block) if @empty_card.block
        return given if given.present?

        element_tag(:p, t("community.kibo_ui_deck.empty", default: "No more cards"), class: css(:empty_text))
      end
    end
  end
end
