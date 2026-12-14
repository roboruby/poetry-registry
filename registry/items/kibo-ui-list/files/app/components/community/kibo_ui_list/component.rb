# frozen_string_literal: true

module Community
  module KiboUiList
    # A list of tasks in groups: full-width panels stacked down the page, each
    # headed by its name and a coloured dot over its rows. groups: and data:
    # are lists of hashes; the server renders every row under the group its
    # group: names, in the order given. with_header draws a group's header
    # from the group's hash (its dot and name without one); with_item draws a
    # row's content from the item's hash (its name in medium type without
    # one). A group's color: is a Tailwind class that sets
    # --kibo-ui-list-color (for example "[--kibo-ui-list-color:#10B981]"),
    # which the default dot reads and which a row can read too, so a dot
    # follows its row into another group.
    #
    # In the browser a row dragged 5px lifts and follows the pointer up and
    # down; the group it overlaps most darkens. Letting go over another group
    # moves the row there, placed by its place in data; over its own group,
    # or over none, it goes back; Escape puts it back too. The keyboard
    # path: Space or Enter lifts the focused row, ArrowUp and ArrowDown move
    # it to the group above or below, Space, Enter or Tab drops it, Escape
    # puts it back; each step is announced politely.
    #
    # Events: community--kibo-ui-list:dragstart, :dragend and :dragcancel,
    # each { active, over } with the row's id and a group's id; and :change
    # with { data }, every row as { id, group } group by group in order, once
    # per drop that moved a row.
    #
    # Adapted from Kibo UI's list (MIT, Copyright (c) 2023 — Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original's
    # ListProvider, ListGroup, ListHeader, ListItems and ListItem are one
    # component here: the provider's groups and data are its options, the
    # header and the row's children its two blocks.
    #
    # @example Groups with coloured dots and an owner on each row
    #   <%= kibo_ui_list(groups: [ { id: "planned", name: "Planned", color: "[--kibo-ui-list-color:#6B7280]" },
    #                              { id: "done", name: "Done", color: "[--kibo-ui-list-color:#10B981]" } ],
    #                    data: [ { id: "1", name: "Write the changelog", group: "planned", owner: "Ada" } ]) do |list| %>
    #     <% list.with_item do |item| %>
    #       <span class="size-2 shrink-0 rounded-full bg-[var(--kibo-ui-list-color)]"></span>
    #       <p class="m-0 flex-1 text-sm font-medium"><%= item[:name] %></p>
    #       <span class="text-xs text-muted-foreground"><%= item[:owner] %></span>
    #     <% end %>
    #   <% end %>
    # @example Keeping the list's moves
    #   <div data-controller="tasks" data-action="community--kibo-ui-list:change->tasks#save">
    #     <%= kibo_ui_list(groups: groups, data: tasks) %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :kibo_ui_list

      IDENTIFIER = "community--kibo-ui-list"

      AGENT_RULES = [
        "groups: is a list of { id:, name:, color: } hashes and data: a list of { id:, name:, group: } hashes, " \
        "group: naming a group's id; any other keys ride along to the blocks. Ids are unique.",
        "A group's color: is a class that sets --kibo-ui-list-color, such as [--kibo-ui-list-color:#10B981]; " \
        "read it in a row with bg-[var(--kibo-ui-list-color)] so the dot follows the row into another group.",
        "with_header { |group| } draws a group's header and with_item { |item| } a row's content, from the " \
        "hashes as given; without them the group's dot and name and the row's name show.",
        "Listen for community--kibo-ui-list:change (detail { data }, every row as { id, group } in order) to " \
        "keep a move; it posts nothing."
      ].freeze

      renders_one :header,
                  doc: "A group's header content, drawn from the group's hash (the block takes it). Without it " \
                       "the group's dot and name show.",
                  renders: lambda { |&block|
                    @header_block = block
                    nil
                  }
      renders_one :item,
                  doc: "A row's content, drawn from the item's hash (the block takes it). Without it the " \
                       "item's name shows in medium type.",
                  renders: lambda { |&block|
                    @item_block = block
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
        on :group do
          controller(IDENTIFIER.to_sym) { target :group }
        end
        on :items do
          controller(IDENTIFIER.to_sym) { target :list }
        end
        on :item do
          controller IDENTIFIER.to_sym do
            target :item
            action :key, on: :keydown
          end
        end
      end

      option :groups, ActiveModel::Type::Value.new,
             doc: "The groups, top to bottom: { id:, name:, color: } hashes, with any other keys the header block reads."
      option :data, ActiveModel::Type::Value.new,
             doc: "The rows: { id:, name:, group: } hashes, group: naming a group's id, in order; any other keys " \
                  "ride along to the item block. A row whose group: names no group is not shown."
      option :label, :string, doc: "The list's accessible name; \"List\" when blank."
      option :group_class, :string, doc: "Classes for each group's panel."
      option :item_class, :string, doc: "Classes for each row."

      part "kibo-ui-list", "The list: a named region",
           states: { "data-dragging" => "a row is lifted" }
      part "kibo-ui-list-group", "One group: its header over its rows, the drop target",
           vars: { "--kibo-ui-list-color" => "the group's colour, from its color: class" },
           states: { "data-over" => "the lifted row overlaps this group most" }
      part "kibo-ui-list-header", "The group's header band"
      part "kibo-ui-list-dot", "The header's coloured dot"
      part "kibo-ui-list-title", "The group's name in the default header"
      part "kibo-ui-list-items", "The group's rows"
      part "kibo-ui-list-item", "One row: focusable, the element a drag starts on",
           states: { "data-dragging" => "the row the pointer carries",
                     "data-lifted" => "the row lifted by the keyboard" }
      part "kibo-ui-list-name", "A row's name when no item block is given"
      part "kibo-ui-list-instructions", "The hidden keyboard instructions every row is described by"

      # Runs the block that declares the header and item blocks, and refuses
      # ids the controller could not tell apart.
      # @api private
      def before_render
        content
        raise ArgumentError, "group ids must be unique" if list_groups.map { _1[:id] }.uniq.size != list_groups.size

        ids = list_items.map { _1[:id] }
        raise ArgumentError, "item ids must be unique" if ids.uniq.size != ids.size
      end

      # The root: a region named for the list.
      def root_attributes
        super({ "role" => "region",
                "aria-label" => label.presence || t("community.kibo_ui_list.label", default: "List") })
      end

      # The groups with string ids, each with its source hash for the header block.
      # @api private
      def list_groups
        @list_groups ||= Array(groups).map do |group|
          hash = group.to_h.transform_keys(&:to_sym)
          { id: hash[:id].to_s, name: hash[:name].to_s, color: hash[:color].to_s, source: group }
        end
      end

      # One group: the drop target, its header and its rows.
      # @api private
      def group_tag(group)
        attrs = element_attributes(:group, { "data-kibo-ui-list-group" => group[:id],
                                             "data-kibo-ui-list-name" => group[:name],
                                             "class" => css(:group, class: [ group[:color], group_class ].compact_blank.join(" ")) })
        element_tag(:div, **attrs) do
          safe_join([ element_tag(:div, header_content(group), **element_attributes(:header)), items_tag(group) ])
        end
      end

      # The instructions every row points to, hidden.
      # @api private
      def instructions_tag
        element_tag(:div, t("community.kibo_ui_list.instructions",
                            default: "To pick up an item, press space or enter. While it is lifted, the arrow keys " \
                                     "move it: up to the group above, down to the group below. Press space or enter " \
                                     "again to drop it, or escape to cancel."),
                    **element_attributes(:instructions, { "id" => instructions_id, "hidden" => true }))
      end

      # The announcements, with %{item} and %{group} for the controller to fill.
      # @api private
      def picked_text = message(:picked, 'Picked up "%{item}" from the "%{group}" group')
      # @api private
      def over_text = message(:over, 'Dragged "%{item}" over the "%{group}" group')
      # @api private
      def moved_text = message(:moved, 'Moved "%{item}" to the "%{group}" group')
      # @api private
      def dropped_text = message(:dropped, 'Dropped "%{item}" into the "%{group}" group')
      # @api private
      def cancelled_text = message(:cancelled, 'Cancelled dragging "%{item}"')

      private

      def list_items
        @list_items ||= Array(data).each_with_index.map do |item, index|
          hash = item.to_h.transform_keys(&:to_sym)
          { id: hash[:id].to_s, name: hash[:name].to_s, group: hash[:group].to_s, index: index, source: item }
        end
      end

      def header_content(group)
        return default_header(group) unless @header_block

        capture(group[:source], &@header_block)
      end

      def default_header(group)
        safe_join([ element_tag(:div, "", **element_attributes(:dot)),
                    element_tag(:p, group[:name], **element_attributes(:title)) ])
      end

      def items_tag(group)
        rows = list_items.select { _1[:group] == group[:id] }
        element_tag(:div, safe_join(rows.map { item_tag(_1) }),
                    **element_attributes(:items, { "data-kibo-ui-list-group" => group[:id] }))
      end

      # One row: a focusable button-like place, the element a drag starts on.
      def item_tag(item)
        attrs = { "role" => "button", "tabindex" => "0", "aria-describedby" => instructions_id,
                  "aria-roledescription" => t("community.kibo_ui_list.role", default: "draggable"),
                  "data-kibo-ui-list-id" => item[:id], "data-kibo-ui-list-name" => item[:name],
                  "data-kibo-ui-list-index" => item[:index].to_s,
                  "class" => css(:item, class: item_class) }
        element_tag(:div, item_content(item), **element_attributes(:item, attrs))
      end

      def item_content(item)
        return element_tag(:p, item[:name], **element_attributes(:name)) unless @item_block

        capture(item[:source], &@item_block)
      end

      # Asked for once: poetry_instance_id answers a new id on every call.
      def instructions_id = @instructions_id ||= "#{poetry_instance_id("kibo-ui-list")}-instructions"

      def message(key, english)
        t("community.kibo_ui_list.#{key}", item: "%{item}", group: "%{group}", default: english)
      end
    end
  end
end
