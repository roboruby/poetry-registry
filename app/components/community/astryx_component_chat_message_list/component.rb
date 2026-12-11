# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentChatMessageList
    # The transcript of a chat outside a chat layout: a focusable polite
    # log (role="log", aria-live="polite", a tab stop with its focus ring
    # inside its own box) holding a column of messages, spaced and padded
    # by density. A short list rests at the bottom (align: :bottom) or the
    # top (align: :top); given a height it scrolls itself. With no rows the
    # empty state shows, centred. streaming: true marks the log aria-busy
    # while a reply streams in, so a screen reader announces the finished
    # message once.
    #
    # The block takes the list: list.message(sender:, ...) renders
    # astryx_component_chat_message with the list's density, which is how
    # the original's messages inherit it. older_url: puts a lazy Turbo
    # frame at the top of the rows holding a spinner: when it scrolls into
    # view Turbo fetches the address, and the answer, rendered with frame:
    # turbo_frame_request_id, puts the older rows and the next frame in its
    # place.
    #
    # Adapted from Astryx's ChatMessageList (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Chat/ChatMessageList.tsx and ChatContext.tsx at
    # v0.7.22. The original's scrollToTopAction is the lazy frame here, and
    # its density context is the builder.
    #
    # @example A conversation in a panel 24rem tall
    #   <%= astryx_component_chat_message_list(id: "transcript", class: "h-96", older_url: messages_path(before: @messages.first.id)) do |list| %>
    #     <% @messages.each do |message| %>
    #       <%= list.message(sender: message.role.to_sym) do %>
    #         <%= poetry_bubble(variant: :secondary) { message.body } %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    # @example The answer to the older frame's request, at the list's density
    #   <%= astryx_component_chat_message_list(frame: turbo_frame_request_id, older_url: (messages_path(before: @older.first.id) if @more)) do |list| %>
    #     <% @older.each do |message| %>
    #       <%= list.message(sender: message.role.to_sym) { poetry_bubble(variant: :secondary) { message.body } } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_chat_message_list

      DENSITIES = %i[compact balanced spacious].freeze
      ALIGNS = %i[bottom top].freeze
      # The spacing steps a gap may take, as the original lists them.
      GAPS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze

      AGENT_RULES = [
        "Render each row with list.message(sender:, ...) so it takes the list's density; other rows (a date " \
        "divider) go in as they are.",
        "Give the list a height (class: \"h-96\", or a flex column with a height) for the rows to rest at the " \
        "bottom and scroll; inside the Astryx chat layout port the rows go straight in, with no list.",
        "older_url: loads older rows through a lazy Turbo frame; answer its request with frame: " \
        "turbo_frame_request_id and the next older_url:.",
        "streaming: true while a reply streams in; with_empty_state shows while there are no rows."
      ].freeze

      renders_one :empty_state, doc: "Shown centred in the list while it has no rows."

      style :density, default: :balanced, variants: DENSITIES,
                      doc: "compact spaces the rows 8px and pads them 8px by 12px; balanced 16px all round; " \
                           "spacious 24px. list.message passes it to each message."
      style :align, default: :bottom, variants: ALIGNS,
                    doc: "Where a short list rests: bottom (above a composer) or top. A full list scrolls the same."

      option :gap, ActiveModel::Type::Value.new,
             doc: "The gap between rows in spacing steps (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8 or 10) over the " \
                  "density's; the padding stays the density's."
      option :streaming, :boolean, default: false,
                                   doc: "Marks the log aria-busy while a reply streams in."
      option :older_url, :string,
             doc: "Where older rows come from: a lazy Turbo frame at the top of the rows, with a spinner, " \
                  "fetches it once it scrolls into view."
      option :loading_older, :boolean, default: false,
                                       doc: "Shows the spinner at the top with no frame: older rows on their way " \
                                            "by another route."
      option :frame, :string,
             doc: "Answers an older frame's request: renders only <turbo-frame id=frame> with the next older " \
                  "frame and the rows. Pass turbo_frame_request_id."

      validates :gap, inclusion: { in: GAPS }, allow_nil: true

      part "astryx-component-chat-message-list", "The log: role=log, aria-live=polite, a tab stop, aria-busy " \
                                                 "while streaming, scrolling its column when it has a height",
           states: {
             "data-density" => { condition: "always", values: DENSITIES.map(&:to_s) },
             "data-align" => { condition: "always", values: ALIGNS.map(&:to_s) },
             "data-gap" => "set with gap:, the step the rows are spaced by"
           }
      part "astryx-component-chat-message-list-column", "The rows' column, padded and spaced by density; " \
                                                        "\"<id>-messages\" when the list has an id"
      part "astryx-component-chat-message-list-older", "The lazy Turbo frame above the rows, holding the " \
                                                       "spinner until its answer takes its place"
      part "astryx-component-chat-message-list-loading", "The row holding the centred spinner"
      part "astryx-component-chat-message-list-empty", "The empty state, centred in the list"

      # Reads the block first, so the empty state it sets is known.
      # @api private
      def before_render
        content
      end

      # The log and its column, or for frame: only the frame answering an
      # older frame's request.
      # @api private
      def call
        return element_tag(:"turbo-frame", rows, id: frame) if frame.present?

        element_tag(:div, element_tag(:div, column_content, **element_attributes(:column, column_attributes)),
                    **root_attributes)
      end

      # One row: astryx_component_chat_message at the list's density, which
      # a density: of its own overrides. The options are the message's
      # (sender:, name:, an id or class).
      # @param options [Hash] astryx_component_chat_message's options
      # @return [ActiveSupport::SafeBuffer] the message
      def message(**options, &block)
        render(Community::AstryxComponentChatMessage::Component.new(**{ density: }.merge(options)), &block)
      end

      # The log's attributes: its role, live region and tab stop, busy
      # while streaming, and its density, alignment and gap for the
      # stylesheet.
      def root_attributes
        attrs = { "role" => "log", "aria-live" => "polite", "tabindex" => "0",
                  "data-density" => density.to_s, "data-align" => align.to_s }
        attrs["aria-busy"] = "true" if streaming
        attrs["data-gap"] = gap_step if gap_step
        super(attrs)
      end

      private

      # The frame or the spinner above, then the rows or the empty state.
      def column_content
        return rows if rows? || !empty_state?

        safe_join([ older, element_tag(:div, empty_state, **element_attributes(:empty)) ].compact)
      end

      # The next older frame, then the block's rows.
      def rows = safe_join([ older, content ].compact)

      def rows? = content.to_s.strip.present?

      # "<id>-messages", a Turbo Stream's target, when the list has an id.
      def column_attributes
        id = root_attributes["id"]
        id.present? ? { "id" => "#{id}-messages" } : {}
      end

      # The lazy frame for older_url:, or the bare spinner for
      # loading_older:.
      def older
        if older_url.present?
          element_tag(:"turbo-frame", loading_row,
                      **element_attributes(:older, { "id" => older_frame_id, "src" => older_url,
                                                     "loading" => "lazy", "target" => "_top" }))
        elsif loading_older
          loading_row
        end
      end

      def loading_row
        element_tag(:div, render(Community::AstryxComponentSpinner::Component.new(size: :md)),
                    **element_attributes(:loading))
      end

      # Named for the address it loads, so the frame an answer puts in
      # place has an id of its own, and the same address names it the same
      # on every render.
      def older_frame_id = "astryx-component-chat-message-list-older-#{Digest::SHA256.hexdigest(older_url)[0, 12]}"

      # The gap as the step's text ("2", "1.5"), or nil.
      def gap_step
        return if gap.nil?

        step = gap.to_f
        step == step.floor ? step.to_i.to_s : step.to_s
      end
    end
  end
end
