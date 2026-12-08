# frozen_string_literal: true

module Community
  module MagicuiAnimatedList
    # A list that reveals its items one at a time, newest on top: every
    # delay: milliseconds the next item springs in from nothing at the top
    # while the ones already shown slide down to make room, until the last
    # has arrived. The server renders the finished list, the last item
    # declared on top; a CSS keyframe holds each item back for its turn and
    # grows it into place, and reduced motion shows the finished list at
    # once. An item a Turbo Stream adds later keeps to the same sequence: a
    # small controller holds it back until a delay: after the last item's
    # turn, then springs it in the same way; a stream that removes an item
    # lets it shrink away while the rest slide up. The list itself is a
    # poetry_animated_list, its own transition off.
    #
    # Adapted from Magic UI's animated-list (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original drives the
    # sequence with a timer and motion's spring and layout animations; here
    # the same spring (stiffness 350, damping 40, mass 1) is sampled into
    # the keyframe's easing, and the push is the arriving item's own row
    # growing (for a streamed item, its bottom margin giving its room back).
    #
    # @example Notifications arriving a second apart, the latest on top
    #   <%= magicui_animated_list(id: "notifications") do |list| %>
    #     <% @notifications.each do |notification| %>
    #       <% list.with_item(id: dom_id(notification)) { render notification } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :magicui_animated_list

      AGENT_RULES = [
        "Declare the items in the order they arrive: the first with_item shows at once at the bottom, " \
        "each later one a delay: after the last, on top.",
        "It plays once per page load, so keep the total (items x delay) to what a visitor will watch.",
        "For live items give the list an id: and turbo_stream.prepend an element (w-full) to it: it arrives a delay: " \
        "after the last item's turn, as the original's do. Give each with_item an id: so a stream can remove it and a morph keeps it."
      ].freeze

      # The required slot, stated statically so checks can flag it unrendered.
      REQUIRED_SLOTS = { item: "at least one item" }.freeze

      # with_item needs its content block, stated statically.
      SLOT_REQUIRED_CONTENT = { item: "the item's content" }.freeze

      renders_many :items,
                   doc: "One item of the list, as the block. Declare them in the order they arrive; the list " \
                        "shows the last on top. id: names the item (the React key), so a Turbo Stream can " \
                        "replace or remove it and a morph keeps it.",
                   renders: lambda { |id: nil, &block|
                     raise ArgumentError, "MagicuiAnimatedList with_item requires a content block" unless block

                     arrivals << [ block, id ]
                     nil
                   }

      option :delay, :integer, default: 1000, doc: "Milliseconds between one item's arrival and the next."

      use_stimulus do
        on :root do
          controller :"community--magicui-animated-list" do
            register
            value :delay
          end
        end
      end

      validates :delay, numericality: { greater_than_or_equal_to: 0 }

      part "magicui-animated-list", "The list, a poetry_animated_list: a column with the newest item on top",
           vars: { "--magicui-animated-list-gap" => "the space between items (1rem)" }
      part "magicui-animated-list-item", "One item's place: hidden until its turn, then it springs in from the " \
                                         "top and its row grows, pushing the items below it down",
           vars: { "--magicui-animated-list-delay" => "how long after the list renders its turn comes" }
      part "magicui-animated-list-item-content", "The item's content, laid out at full size inside the growing row"

      # Enforces at least one item.
      # @api private
      def before_render
        raise ArgumentError, "MagicuiAnimatedList requires at least one with_item" unless items?
      end

      # The poetry_animated_list's options: this component's root markup,
      # classes, controller and the caller's attributes, worn by the animated
      # list's root. Its own stream transition is off: the controller here
      # runs the original's arrivals instead.
      # @api private
      def list_options
        { as: :div, animate: false, identity: self.class.component_title }
          .merge(Poetry::Core::HTML::Attributes.merged({ "data-slot" => root_slot }, stimulus_attributes_for(:root), html_attributes))
          .symbolize_keys
      end

      # The items newest first: each block, its id and its place in the
      # order of arrival.
      # @api private
      def items_newest_first
        arrivals.each_with_index.map { |(block, id), turn| [ block, id, turn ] }.reverse
      end

      # One item's markup: its id, and its turn as the keyframe's delay.
      # @api private
      def item_attributes(turn, id)
        element_attributes(:item, { "id" => id, "style" => "--magicui-animated-list-delay: #{turn * delay}ms" }.compact)
      end

      private

      # The item blocks and ids in the order they arrive.
      def arrivals
        @arrivals ||= []
      end
    end
  end
end
