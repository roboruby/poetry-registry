# frozen_string_literal: true

module Community
  module KiboUiKanban
    # A kanban board: a row of columns, each a muted panel headed by its name
    # over a scrolling list of cards. columns: and data: are lists of hashes;
    # the server renders every card under the column its column: names, in
    # the order given. with_header draws a column's header from the column's
    # hash (its name without one); with_card draws a card's content from the
    # item's hash (its name in medium type without one).
    #
    # In the browser a card dragged 5px lifts: it stays in its list as a
    # faded copy that moves to where it would land, and a copy ringed in the
    # primary colour follows the pointer. The landing follows the card or
    # column whose centre is nearest the lifted copy's: above or below that
    # card by its middle, at the end of a column that is nearest itself, and
    # that column then wears its ring. Letting go drops the card there;
    # Escape, or a cancelled pointer, puts it back. The keyboard path: Space
    # or Enter lifts the focused card, ArrowUp and ArrowDown move it within
    # its column, ArrowLeft and ArrowRight to the column beside it, Space,
    # Enter or Tab drops it, Escape puts it back; each step is announced
    # politely.
    #
    # Events, each { active, over } with card or column ids:
    # community--kibo-ui-kanban:dragstart, :dragover (each new card or column
    # under the lifted card), :dragend and :dragcancel; and :change with
    # { data }, every card as { id, column } column by column in order, once
    # per drop that changed the order.
    #
    # Adapted from Kibo UI's kanban (MIT, Copyright (c) 2023 — Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original's
    # KanbanProvider, KanbanBoard, KanbanHeader, KanbanCards and KanbanCard
    # are one component here: the provider's columns and data are its
    # options, the header and the card's children its two blocks.
    #
    # @example A board with coloured column dots and an owner on each card
    #   <%= kibo_ui_kanban(columns: [ { id: "planned", name: "Planned", dot: "bg-[#6B7280]" },
    #                                 { id: "done", name: "Done", dot: "bg-[#10B981]" } ],
    #                      data: [ { id: "1", name: "Write the changelog", column: "planned", owner: "Ada" } ],
    #                      class: "h-[26rem]") do |kanban| %>
    #     <% kanban.with_header do |column| %>
    #       <%= tag.span(class: [ "size-2 rounded-full", column[:dot] ]) %> <%= column[:name] %>
    #     <% end %>
    #     <% kanban.with_card do |item| %>
    #       <p class="m-0 text-sm font-medium"><%= item[:name] %></p>
    #       <p class="m-0 text-xs text-muted-foreground"><%= item[:owner] %></p>
    #     <% end %>
    #   <% end %>
    # @example Keeping the board's order
    #   <div data-controller="tasks" data-action="community--kibo-ui-kanban:change->tasks#save">
    #     <%= kibo_ui_kanban(columns: columns, data: tasks) %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :kibo_ui_kanban

      IDENTIFIER = "community--kibo-ui-kanban"

      AGENT_RULES = [
        "columns: is a list of { id:, name: } hashes and data: a list of { id:, name:, column: } hashes, column: " \
        "naming a column's id; any other keys ride along to the blocks. Ids are unique.",
        "with_header { |column| } draws a column's header and with_card { |item| } a card's content, from the " \
        "hashes as given; without them the column's and the card's name show.",
        "Give the board a height with class: (h-[26rem]) for its columns to scroll; a column is at least " \
        "--kibo-ui-kanban-column-min wide (12rem), and the board scrolls sideways past that.",
        "Listen for community--kibo-ui-kanban:change (detail { data }, every card as { id, column } in order) " \
        "to keep a move; it posts nothing."
      ].freeze

      renders_one :header,
                  doc: "A column's header, drawn from the column's hash (the block takes it). Without it the " \
                       "column's name shows.",
                  renders: lambda { |&block|
                    @header_block = block
                    nil
                  }
      renders_one :card,
                  doc: "A card's content, drawn from the item's hash (the block takes it). Without it the " \
                       "item's name shows in medium type.",
                  renders: lambda { |&block|
                    @card_block = block
                    nil
                  }

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :picked_message, from: :picked_text
            value :over_message, from: :over_text
            value :moved_message, from: :moved_text
            value :dropped_message, from: :dropped_text
            value :cancelled_message, from: :cancelled_text
          end
        end
        on :board do
          controller(IDENTIFIER.to_sym) { target :board }
        end
        on :cards do
          controller(IDENTIFIER.to_sym) { target :list }
        end
        on :item do
          controller IDENTIFIER.to_sym do
            target :item
            action :key, on: :keydown
          end
        end
      end

      option :columns, ActiveModel::Type::Value.new,
             doc: "The columns, left to right: { id:, name: } hashes, with any other keys the header block reads."
      option :data, ActiveModel::Type::Value.new,
             doc: "The cards: { id:, name:, column: } hashes, column: naming a column's id, in order; any other " \
                  "keys ride along to the card block. A card whose column: names no column is not shown."
      option :label, :string, doc: "The board's accessible name; \"Kanban board\" when blank."
      option :column_class, :string, doc: "Classes for each column's panel."
      option :card_class, :string, doc: "Classes for each card's surface (Poetry's Card)."

      part "kibo-ui-kanban", "The board: a named region that scrolls sideways when its columns are wider than it",
           states: { "data-dragging" => "a card is lifted" },
           vars: { "--kibo-ui-kanban-column-min" => "the narrowest a column gets before the board scrolls (12rem)" }
      part "kibo-ui-kanban-grid", "The row of columns"
      part "kibo-ui-kanban-board", "One column: its header over its scrolling cards, the drop target",
           states: { "data-over" => "the lifted card's centre is nearest this column's own" }
      part "kibo-ui-kanban-header", "The column's header"
      part "kibo-ui-kanban-cards", "The column's list of cards, inside Poetry's scroll area"
      part "kibo-ui-kanban-item", "One card's place: focusable, the element a drag starts on",
           states: { "data-lifted" => "lifted by the keyboard, or the copy that follows the pointer",
                     "data-ghost" => "the faded copy showing where a dragged card would land",
                     "data-overlay" => "the copy that follows the pointer",
                     "data-settling" => "the dropped card, hidden while the copy settles over it" }
      part "kibo-ui-kanban-name", "A card's name when no card block is given"
      part "kibo-ui-kanban-instructions", "The hidden keyboard instructions every card is described by"

      # Runs the block that declares the header and card blocks, and refuses
      # ids the controller could not tell apart.
      # @api private
      def before_render
        content
        raise ArgumentError, "column ids must be unique" if board_columns.map { _1[:id] }.uniq.size != board_columns.size

        ids = board_items.map { _1[:id] }
        raise ArgumentError, "card ids must be unique" if ids.uniq.size != ids.size
      end

      # The root: a region named for the board.
      def root_attributes
        super({ "role" => "region",
                "aria-label" => label.presence || t("community.kibo_ui_kanban.label", default: "Kanban board") })
      end

      # The columns with string ids, each with its source hash for the header block.
      # @api private
      def board_columns
        @board_columns ||= Array(columns).map do |column|
          hash = column.to_h.transform_keys(&:to_sym)
          { id: hash[:id].to_s, name: hash[:name].to_s, source: column }
        end
      end

      # One column: the drop target, its header, and its cards in Poetry's scroll area.
      # @api private
      def board_tag(column)
        attrs = element_attributes(:board, { "data-kibo-ui-kanban-column" => column[:id],
                                             "data-kibo-ui-kanban-name" => column[:name],
                                             "class" => css(:board, class: column_class) })
        element_tag(:div, **attrs) do
          safe_join([ element_tag(:div, header_content(column), **element_attributes(:header)), cards_tag(column) ])
        end
      end

      # The instructions every card points to, hidden.
      # @api private
      def instructions_tag
        element_tag(:div, t("community.kibo_ui_kanban.instructions",
                            default: "To pick up a card, press space or enter. While it is lifted, the arrow keys " \
                                     "move it: up and down within its column, left and right to the next column. " \
                                     "Press space or enter again to drop it, or escape to cancel."),
                    **element_attributes(:instructions, { "id" => instructions_id, "hidden" => true }))
      end

      # The announcements, with %{card}, %{column}, %{position} and %{count} for the controller to fill.
      # @api private
      def picked_text = message(:picked, 'Picked up the card "%{card}" from the "%{column}" column')
      # @api private
      def over_text = message(:over, 'Dragged the card "%{card}" over the "%{column}" column')
      # @api private
      def moved_text = message(:moved, 'Moved the card "%{card}" to position %{position} of %{count} in the ' \
                                       '"%{column}" column')
      # @api private
      def dropped_text = message(:dropped, 'Dropped the card "%{card}" into the "%{column}" column')
      # @api private
      def cancelled_text = message(:cancelled, 'Cancelled dragging the card "%{card}"')

      private

      def board_items
        @board_items ||= Array(data).map do |item|
          hash = item.to_h.transform_keys(&:to_sym)
          { id: hash[:id].to_s, name: hash[:name].to_s, column: hash[:column].to_s, source: item }
        end
      end

      def header_content(column)
        return column[:name] unless @header_block

        capture(column[:source], &@header_block)
      end

      # The column's cards inside Poetry's scroll area, named for the column.
      def cards_tag(column)
        items = board_items.select { _1[:column] == column[:id] }
        list = element_tag(:div, safe_join(items.map { item_tag(_1) }),
                           **element_attributes(:cards, { "data-kibo-ui-kanban-column" => column[:id] }))
        render(Poetry::Ui::ScrollArea::Component.new(label: column[:name].presence || column[:id], class: css(:scroll))) { list }
      end

      # One card: a focusable button-like place holding Poetry's Card.
      def item_tag(item)
        attrs = { "role" => "button", "tabindex" => "0", "aria-describedby" => instructions_id,
                  "aria-roledescription" => t("community.kibo_ui_kanban.role", default: "sortable"),
                  "data-kibo-ui-kanban-id" => item[:id], "data-kibo-ui-kanban-name" => item[:name] }
        card = Poetry::Ui::Card::Component.new(class: css(:card, class: card_class), content_class: css(:content))
        element_tag(:div, **element_attributes(:item, attrs)) { render(card) { card_content(item) } }
      end

      def card_content(item)
        return element_tag(:p, item[:name], **element_attributes(:name)) unless @card_block

        capture(item[:source], &@card_block)
      end

      # Asked for once: poetry_instance_id answers a new id on every call.
      def instructions_id = @instructions_id ||= "#{poetry_instance_id("kibo-ui-kanban")}-instructions"

      def message(key, english)
        t("community.kibo_ui_kanban.#{key}", card: "%{card}", column: "%{column}", position: "%{position}",
                                             count: "%{count}", default: english)
      end
    end
  end
end
