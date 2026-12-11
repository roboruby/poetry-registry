# frozen_string_literal: true

module Community
  module AstryxComponentCommentPin
    # The anchor for comments attached to an image, a document or a canvas:
    # one button that shows who commented, how many threads it stands for and
    # whether any are unread. A single pin shows the lead participant's face;
    # a group shows up to three circles (the third an ellipsis when more
    # people took part), the thread total and an unread dot. The button keeps
    # no state: the host places it, marks it highlighted while its thread is
    # open, and wires what it opens (data actions, a command, aria-expanded
    # all reach the button). Its label is the button's name and the tooltip
    # above it. A disabled pin keeps its tab stop, shows no tooltip and runs
    # none of the host's actions.
    #
    # Adapted from Astryx's CommentPin (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/CommentPin/CommentPin.tsx at v0.7.22.
    #
    # @example A pin for one thread, and a group with unread activity
    #   <%= astryx_component_comment_pin(label: "Open comment from Maya Chen",
    #         participants: [ { id: "maya", name: "Maya Chen" } ]) %>
    #   <%= astryx_component_comment_pin(label: "Open 5 comments, 2 unread", size: :md, thread_count: 5, unread_count: 2,
    #         participants: [ { id: "ami", name: "Ami Pena", src: "https://i.pravatar.cc/256?img=5" },
    #                         { id: "drew", name: "Drew Young" } ]) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_comment_pin

      SIZES = %i[sm md lg].freeze
      # The participant circle's diameter for each pin size.
      FACES = { sm: 20, md: 24, lg: 28 }.freeze
      # The most circles a group shows, the overflow one included.
      MAX_CIRCLES = 3
      # Handlers the host wired that a disabled pin must not run.
      WITHHELD = %w[data-action data-command command commandfor onclick].freeze

      AGENT_RULES = [
        "label: is the pin's accessible name and its tooltip: say what it opens (Open comment from Maya Chen) and add grouped or unread context.",
        "Pass every distinct participant, lead first: the pin shows the first for one thread, and up to three circles for a group, an ellipsis circle in place of the rest.",
        "The pin has no coordinates and opens nothing. Place it with classes on the pin and give it the host's data action, or command and commandfor.",
        "highlighted: is visual only. Pass it while the area the pin opens is open, and put aria-expanded on the pin yourself."
      ].freeze

      option :label, :string, doc: "The action's name, read by assistive tech and shown in the tooltip above the pin."
      option :participants, ActiveModel::Type::Value.new, default: [],
                                                          doc: "Distinct people, lead first, as hashes with id:, name: and optional src:."
      option :size, :symbol, default: :sm, doc: "sm, md or lg: a 28, 32 or 36px pin with 20, 24 or 28px circles."
      option :thread_count, :integer, default: 1, doc: "Threads this pin stands for. Above 1 the group form shows the total."
      option :unread_count, :integer, default: 0, doc: "Threads with unread activity, capped at thread_count. Above 0 shows the unread dot."
      option :highlighted, :boolean, default: false, doc: "Draws a 2px ring in the primary colour: the pin whose thread is open."
      option :disabled, :boolean, default: false, doc: "Half opacity, aria-disabled, no tooltip, and none of the host's actions."

      validates :size, inclusion: { in: SIZES }
      validates :label, presence: true

      part "astryx-component-comment-pin", "The button: a speech-bubble pill with its bottom-start corner at 2px. With a tooltip it is the tooltip's trigger (slot tooltip-trigger), found by its class",
           states: {
             "data-size" => { condition: "always", values: SIZES.map(&:to_s) },
             "data-grouped" => "set for more than one thread",
             "data-unread" => "set when any thread is unread",
             "data-highlighted" => "set while it is the current target",
             "data-disabled" => "set when disabled"
           }
      part "astryx-component-comment-pin-faces", "The participants' circles, hidden from assistive tech"
      part "astryx-component-comment-pin-trailing", "The thread total and the unread dot, hidden from assistive tech"
      part "astryx-component-comment-pin-count", "The thread total, in tabular numbers"

      # The pin, inside a tooltip unless it is disabled.
      # @api private
      def call
        return pin(nil) if disabled

        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200, class: css(:tooltip),
                                                  content_class: css(:bubble))) do |tip|
          tip.with_trigger(compose: true) { |wiring| pin(wiring) }
          label
        end
      end

      # The button's attributes: its name, its state as data attributes the
      # stylesheet reads, and the host's own, less the actions a disabled pin
      # must not run.
      # @api private
      def root_attributes(attrs = {})
        own = { "type" => "button", "aria-label" => label, "data-size" => size.to_s }
        own["data-grouped"] = "" if grouped?
        own["data-unread"] = "" if unread?
        own["data-highlighted"] = "" if highlighted
        if disabled
          own["aria-disabled"] = "true"
          own["data-disabled"] = ""
        end
        merged = super(own.merge(attrs))
        disabled ? merged.except(*WITHHELD) : merged
      end

      private

      def pin(wiring)
        own = wiring ? root_attributes.except("data-slot") : root_attributes
        attrs = wiring ? Poetry::Core::HTML::Attributes.merged(own, wiring) : own
        element_tag(:button, safe_join([ faces, trailing ].compact), **attrs.symbolize_keys)
      end

      def grouped? = thread_total > 1

      def unread? = unread_total.positive?

      def thread_total = thread_count.to_i >= 1 ? thread_count.to_i : 1

      def unread_total = [ [ unread_count.to_i, 0 ].max, thread_total ].min

      # The distinct people, as hashes with symbol keys: one for a single
      # pin, all of them for a group.
      def distinct
        people = Array(participants).map { |person| person.to_h.symbolize_keys }.uniq { |person| person[:id] }
        people = [ { id: "anonymous", name: "" } ] if people.empty?
        grouped? ? people : people.first(1)
      end

      def faces
        content_tag(:span, grouped? ? group : single, class: css(:faces), "data-slot": "astryx-component-comment-pin-faces", "aria-hidden": "true")
      end

      def face_size = FACES.fetch(size)

      def single
        person = distinct.first
        render(Community::AstryxComponentAvatar::Component.new(name: person[:name], src: person[:src], size: face_size, tooltip: false))
      end

      def group
        people = distinct
        overflow = people.length > MAX_CIRCLES
        shown = overflow ? people.first(MAX_CIRCLES - 1) : people
        render(Community::AstryxComponentAvatarGroup::Component.new(size: face_size, label: label)) do |circles|
          parts = shown.map { |person| circles.avatar(name: person[:name], src: person[:src], tooltip: false) }
          parts << circles.overflow(count: people.length - shown.length, text: ellipsis, class: css(:overflow)) if overflow
          safe_join(parts)
        end
      end

      def ellipsis
        render Poetry::Ui::Icon::Component.new(name: :ellipsis, class: css(:ellipsis), "aria-hidden": "true")
      end

      def trailing
        return unless grouped? || unread?

        parts = []
        parts << content_tag(:span, thread_total, class: css(:count), "data-slot": "astryx-component-comment-pin-count") if grouped?
        parts << render(Community::AstryxComponentStatusDot::Component.new(variant: :accent, label: "")) if unread?
        content_tag(:span, safe_join(parts), class: css(:trailing), "data-slot": "astryx-component-comment-pin-trailing", "aria-hidden": "true")
      end
    end
  end
end
