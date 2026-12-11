# frozen_string_literal: true

module Community
  module CultUiKanbanBoard
    # A kanban board: columns of cards, each column headed by its status
    # glyph (a grey ring for todo, an amber clock for in-progress, a green
    # check for done), its title and its count. A card shows its tags as
    # tinted chips, its title, its assignee's avatar and a date; cards in a
    # done column are dimmed with their title struck through. The server
    # renders the board as given. A card dragged onto another column (or
    # moved with the Left and Right arrow keys while it has focus) goes to
    # the end of that column, the counts follow, and the board dispatches a
    # move event with the card's id and both column ids, for the host to
    # keep the move.
    #
    # Adapted from cult-ui's kanban-board (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # exports a column component and leaves the board and the move to its
    # demo; this one renders the whole board from columns: and moves the
    # card itself.
    #
    # @example A board whose moves a controller of the page keeps
    #   <div data-controller="tasks" data-action="community--cult-ui-kanban-board:move->tasks#persist">
    #     <%= cult_ui_kanban_board(columns: [
    #           { id: "todo", title: "Backlog", status: "todo", cards: [
    #             { id: "1", title: "Draft Q2 nurture email series", tags: [ { label: "Campaign", variant: "feature" } ],
    #               assignee: { name: "Anika Patel" }, date: "Jan 8" }
    #           ] },
    #           { id: "in-progress", title: "In flight", status: "in-progress", cards: [] },
    #           { id: "done", title: "Launched", status: "done", cards: [] }
    #         ]) %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :cult_ui_kanban_board

      IDENTIFIER = "community--cult-ui-kanban-board"

      # The column statuses, each with its glyph: the original's three.
      STATUSES = %w[todo in-progress done].freeze

      # The tag colours a card's tag may name; any other is drawn as feature.
      TAG_VARIANTS = %w[feature bug design done improvement docs].freeze

      # The original's column glyphs, drawn on a 24 unit grid.
      GLYPHS = {
        "todo" => [ [ :circle, { "cx" => "12", "cy" => "12", "r" => "10" } ] ],
        "in-progress" => [ [ :circle, { "cx" => "12", "cy" => "12", "r" => "10" } ],
                           [ :polyline, { "points" => "12 6 12 12 16 14" } ] ],
        "done" => [ [ :circle, { "cx" => "12", "cy" => "12", "r" => "10" } ],
                    [ :path, { "d" => "m9 12 2 2 4-4" } ] ]
      }.freeze

      AGENT_RULES = [
        "columns: is a list of { id:, title:, status:, cards: } hashes; status: is todo, in-progress or done and " \
        "picks the glyph (done also dims its cards and strikes their titles).",
        "A card is { id:, title:, tags: [ { label:, variant: } ], assignee: { name:, avatar: }, date: }; variant: is " \
        "feature, bug, design, done, improvement or docs. Card ids are unique on the board.",
        "A card dragged onto another column, or moved with Left and Right while focused, goes to the end of that " \
        "column, and the board dispatches community--cult-ui-kanban-board:move with detail " \
        "{ cardId, fromColumnId, toColumnId }. It posts nothing: listen for the event to keep the move."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :moved_message, from: :moved_text
          end
        end
        on :column do
          controller(IDENTIFIER.to_sym) { target :column }
        end
        on :count do
          controller(IDENTIFIER.to_sym) { target :count }
        end
        on :zone do
          controller IDENTIFIER.to_sym do
            target :zone
            action :over, on: :dragover
            action :leave, on: :dragleave
            action :drop, on: :drop
          end
        end
        on :list do
          controller(IDENTIFIER.to_sym) { target :list }
        end
        on :card do
          controller IDENTIFIER.to_sym do
            target :card
            action :start, on: :dragstart
            action :finish, on: :dragend
            action :key, on: :keydown
          end
        end
        on :live do
          controller(IDENTIFIER.to_sym) { target :live }
        end
      end

      option :columns, ActiveModel::Type::Value.new,
             doc: "The columns, in order: a list of { id:, title:, status:, cards: } hashes. status: is todo, " \
                  "in-progress or done (the id when blank, todo when neither names one). Each card is { id:, " \
                  "title:, tags: [ { label:, variant: } ], assignee: { name:, avatar: }, date: }; tags:, " \
                  "assignee: and date: may be left out, and avatar: is an image URL (initials without one)."
      option :label, :string, doc: "The board's accessible name; \"Kanban board\" when blank."

      part "cult-ui-kanban-board", "The named scroll region holding the board; the controller rides here"
      part "cult-ui-kanban-board-grid", "The row of columns"
      part "cult-ui-kanban-board-column", "One column",
           states: { "data-status" => { condition: "always", values: STATUSES } }
      part "cult-ui-kanban-board-header", "The column's glyph, title and count; fades down on load"
      part "cult-ui-kanban-board-glyph", "The column's status glyph, in its own colour"
      part "cult-ui-kanban-board-title", "The column's title, which names its list"
      part "cult-ui-kanban-board-count", "The number of cards in the column; pops when it changes"
      part "cult-ui-kanban-board-zone", "The drop target under the header",
           states: { "data-drag-over" => "present while a card is dragged over it" }
      part "cult-ui-kanban-board-indicator", "The line that shows at the top of a drop target"
      part "cult-ui-kanban-board-list", "The column's list of cards"
      part "cult-ui-kanban-board-card", "One card: focusable, draggable, named by its title",
           states: { "data-dragging" => "present while the card is dragged" }
      part "cult-ui-kanban-board-tags", "The card's tags"
      part "cult-ui-kanban-board-tag", "One tag chip",
           states: { "data-variant" => { condition: "always", values: TAG_VARIANTS } }
      part "cult-ui-kanban-board-card-title", "The card's title; struck through in a done column"
      part "cult-ui-kanban-board-footer", "The card's avatar and date"
      part "cult-ui-kanban-board-date", "The card's date"
      part "cult-ui-kanban-board-hint", "The keyboard hint every card is described by, hidden"
      part "cult-ui-kanban-board-live", "The polite live region that announces a move"

      # Raises for a board the controller could not move cards on.
      # @api private
      def before_render
        raise ArgumentError, "columns: must hold at least one column" if board_columns.empty?

        board_columns.each do |column|
          raise ArgumentError, "each column needs an id: and a title:" if column[:id].empty? || column[:title].empty?
          column[:cards].each { |card| raise ArgumentError, "each card needs an id: and a title:" if card[:id].empty? || card[:title].empty? }
        end
        raise ArgumentError, "column ids must be unique" if board_columns.map { |column| column[:id] }.uniq.size != board_columns.size

        ids = board_columns.flat_map { |column| column[:cards].map { |card| card[:id] } }
        raise ArgumentError, "card ids must be unique on the board" if ids.uniq.size != ids.size
      end

      # The columns, read from columns: with string ids and known statuses
      # and variants.
      #
      # @return [Array<Hash>]
      def board_columns
        @board_columns ||= begin
          cards = 0
          Array(columns).each_with_index.map do |column, index|
            column = column.to_h.transform_keys(&:to_sym)
            status = column[:status].to_s.presence || column[:id].to_s
            { id: column[:id].to_s, title: column[:title].to_s, status: STATUSES.include?(status) ? status : "todo",
              title_id: "#{base_id}-column-#{index}",
              cards: Array(column[:cards]).map { |card| card_entry(card, "#{base_id}-card-#{cards += 1}") } }
          end
        end
      end

      # The root: a scroll region named for the board, reachable by keyboard.
      def root_attributes
        super({ "role" => "region", "tabindex" => "0",
                "aria-label" => label.presence || t("community.cult_ui_kanban_board.label", default: "Kanban board") })
      end

      # One column's attributes: its status and its id, which the move
      # event carries. Its title names its list.
      # @api private
      def column_attributes(column)
        element_attributes(:column, { "data-status" => column[:status], "data-column-id" => column[:id] })
      end

      # The column's status glyph.
      # @api private
      def glyph(column)
        shapes = GLYPHS.fetch(column[:status]).map { |name, shape| content_tag(name, "", shape) }
        content_tag(:svg, safe_join(shapes), { "data-slot" => "cult-ui-kanban-board-glyph", "class" => css(:glyph),
                                               "width" => "13", "height" => "13", "viewBox" => "0 0 24 24",
                                               "fill" => "none", "stroke" => "currentColor", "stroke-width" => "2.2",
                                               "stroke-linecap" => "round", "stroke-linejoin" => "round",
                                               "aria-hidden" => "true", "focusable" => "false" })
      end

      # One card: focusable and draggable, named by its title and described
      # by the keyboard hint.
      # @api private
      def card_tag(card)
        markup = { "draggable" => "true", "tabindex" => "0", "data-card-id" => card[:id],
                   "aria-labelledby" => card[:title_id], "aria-describedby" => hint_id }
        element_tag(:li, **element_attributes(:card, markup)) do
          safe_join([ tags_tag(card), element_tag(:div, card[:title], **element_attributes(:card_title, { "id" => card[:title_id] })),
                      footer_tag(card) ].compact)
        end
      end

      # The hint's id, which every card's description points to.
      # @api private
      def hint_id = "#{base_id}-hint"

      # The words that tell a keyboard user how to move a card.
      # @api private
      def hint_text
        t("community.cult_ui_kanban_board.hint", default: "Press Left Arrow or Right Arrow to move this card to the " \
                                                          "previous or next column.")
      end

      # The announcement of a move, with %{card} and %{column} for the
      # controller to fill.
      # @api private
      def moved_text
        t("community.cult_ui_kanban_board.moved", card: "%{card}", column: "%{column}",
                                                   default: "%{card} moved to %{column}.")
      end

      private

      # Asked for once: poetry_instance_id answers a new id on every call.
      def base_id = @base_id ||= poetry_instance_id("cult-ui-kanban-board")

      def card_entry(card, title_id)
        card = card.to_h.transform_keys(&:to_sym)
        assignee = card[:assignee].presence&.to_h&.transform_keys(&:to_sym)
        { id: card[:id].to_s, title: card[:title].to_s, date: card[:date].presence&.to_s, title_id: title_id,
          tags: Array(card[:tags]).map { |tag| tag_entry(tag) },
          assignee: assignee && { name: assignee[:name].to_s, avatar: assignee[:avatar].presence&.to_s } }
      end

      def tag_entry(tag)
        tag = tag.to_h.transform_keys(&:to_sym)
        { label: tag[:label].to_s, variant: TAG_VARIANTS.include?(tag[:variant].to_s) ? tag[:variant].to_s : "feature" }
      end

      def tags_tag(card)
        return if card[:tags].empty?

        element_tag(:div, **element_attributes(:tags)) do
          safe_join(card[:tags].map { |tag| element_tag(:span, tag[:label], **element_attributes(:tag, { "data-variant" => tag[:variant] })) })
        end
      end

      def footer_tag(card)
        return unless card[:assignee] || card[:date]

        element_tag(:div, **element_attributes(:footer)) do
          safe_join([ (card[:assignee] ? avatar(card[:assignee]) : element_tag(:span, "", "aria-hidden" => "true")),
                      (element_tag(:span, card[:date], **element_attributes(:date)) if card[:date]) ].compact)
        end
      end

      # Poetry's avatar at the original's 22 px, named for the person, with
      # their initials under the image (or alone without one).
      def avatar(person)
        render(Poetry::Ui::Avatar::Component.new(src: person[:avatar], label: person[:name].presence, class: css(:avatar))) do
          initials(person[:name])
        end
      end

      # The original's initials: the first letter of each word, two at most.
      def initials(name)
        words = name.to_s.split.presence || [ "?" ]
        words.map { |word| word[0] }.join[0, 2].upcase
      end
    end
  end
end
