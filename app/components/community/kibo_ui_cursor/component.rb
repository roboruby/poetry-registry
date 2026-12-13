# frozen_string_literal: true

module Community
  module KiboUiCursor
    # A collaborator's cursor for realtime interfaces: an arrow pointer with
    # an optional pill beside it holding a name, a message, or both. The
    # pointer takes the text colour and the pill its own fill, so a tinted
    # cursor is a pair of classes. When the pill holds both lines its top
    # start corner squares off and the name softens. Placement is the
    # host's: pass `class:` with the offsets, in a relatively positioned
    # frame. The cursor ignores the pointer and cannot be selected.
    #
    # Adapted from Kibo UI's cursor (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original's
    # Cursor, CursorPointer, CursorBody, CursorName and CursorMessage are
    # one component here: the name and message are options, and the
    # per-part classes are seams.
    #
    # @example A named cursor with a message, placed in a frame
    #   <div class="relative h-64">
    #     <%= kibo_ui_cursor(name: "@haydenbleasel", message: "Can we adjust the color?", class: "absolute top-8 left-8") %>
    #   </div>
    # @example A tinted cursor
    #   <%= kibo_ui_cursor(name: "Hayden", pointer_class: "text-indigo-500", body_class: "bg-indigo-50 text-indigo-700") %>
    # @example Only the pointer
    #   <%= kibo_ui_cursor %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_cursor

      AGENT_RULES = [
        "name: and message: fill the pill; leave both out for a bare pointer. Give both for the two-line pill.",
        "A tint is pointer_class: (the arrow's colour, a text-* class) and body_class: (the pill's bg-* and text-* pair).",
        "Position the cursor with class: (absolute offsets) inside a relatively positioned frame."
      ].freeze

      option :name, :string, doc: "The collaborator's name, the first line of the pill."
      option :message, :string, doc: "What they are saying, the second line when a name is also given."
      option :pointer_class, :string, doc: "Classes for the arrow, such as a text colour it is drawn in."
      option :body_class, :string, doc: "Classes for the pill, such as a bg-* and text-* pair."

      part "kibo-ui-cursor", "The root span: pointer-transparent, not selectable, the anchor the pill sits against"
      part "kibo-ui-cursor-pointer", "The arrow, drawn in the current text colour"
      part "kibo-ui-cursor-body", "The pill, when a name or a message is given",
           states: { "data-stacked" => { condition: "when both a name and a message are given", values: %w[true] } }
      part "kibo-ui-cursor-name", "The name line"
      part "kibo-ui-cursor-message", "The message line"

      private

      def body? = name.present? || message.present?

      def stacked? = name.present? && message.present?

      def pointer_attributes = element_attributes(:pointer, { "class" => classnames(css(:pointer), pointer_class) })

      def body_attributes
        element_attributes(:body, { "class" => classnames(css(:body), (css(:body_stacked) if stacked?), body_class),
                                    "data-stacked" => (stacked? ? "true" : nil) })
      end
    end
  end
end
