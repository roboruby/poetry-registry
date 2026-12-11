# frozen_string_literal: true

module Community
  module CultUiFoldedCard
    # A card whose top-right corner is folded over: the card is clipped by an
    # eight-sided shape with a 40px diagonal cut at that corner, a square in
    # the muted colour with a border on two sides sits in the cut so the corner
    # reads as a dog-ear, and a one-pixel ring in the border colour follows the
    # shape. The preview (a dashed grid behind whatever the slot holds) is
    # over a footer with a title, a badge and a description. With href: the
    # whole card is a link, otherwise a plain block. It is all CSS from the
    # item's stylesheet, with no JavaScript.
    #
    # Adapted from cult-ui's folded-card (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # is a set of parts a page arranges by hand; this is one component with
    # slots that places them as the original's demo does. Its speech-bubble
    # tail is the chat_tail method, for a preview that draws a conversation.
    #
    # @example A linked card with a preview
    #   <%= cult_ui_folded_card(href: "/templates/chatbot") do |card| %>
    #     <% card.with_preview do %>
    #       <div class="relative h-8 w-24 rounded-full border border-border bg-card">
    #         <%= card.chat_tail(side: :left, class: "absolute bottom-[-3px] left-[-6px] size-5") %>
    #       </div>
    #     <% end %>
    #     <% card.with_title { "Chatbot" } %>
    #     <% card.with_badge { "Next.js" } %>
    #     <% card.with_description { "A chatbot template with streaming replies." } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_folded_card

      TITLE_TAGS = %i[h1 h2 h3 h4 h5 h6].freeze
      SIDES = %i[left right].freeze

      # The bubble's tail, in a 24 x 24 box, and its outline.
      TAIL_FILL = "M27-19C15.954-19 7-10.046 7 1c0 .335.008.669.025 1H7v10a15 15 0 01-3 9c4.116 0 7.845-1.658 " \
                  "10.555-4.342A19.915 19.915 0 0027 21c11.046 0 20-8.954 20-20s-8.954-20-20-20z"
      TAIL_STROKE = "M7.025 2v1h1.05l-.052-1.05-.998.05zM7 2V1H6v1h1zm-3 19l-.8-.6L2 22h2v-1zm10.555-4.342l.623-.783-.695" \
                    "-.553-.631.625.703.71zM8 1c0-10.493 8.507-19 19-19v-2C15.402-20 6-10.598 6 1h2zm.023.95A19.327 " \
                    "19.327 0 018 1H6c0 .352.009.702.026 1.05l1.997-.1zM7 3h.025V1H7v2zm1 9V2H6v10h2zm-3.2 9.6A16 16 " \
                    "0 008 12H6a14 14 0 01-2.8 8.4l1.6 1.2zm9.052-5.653A13.952 13.952 0 014 20v2c4.39 0 8.37-1.77 " \
                    "11.259-4.632l-1.407-1.42zM27 20c-4.47 0-8.577-1.542-11.822-4.125l-1.245 1.565A20.915 20.915 0 " \
                    "0027 22v-2zM46 1c0 10.493-8.507 19-19 19v2c11.598 0 21-9.402 21-21h-2zM27-18c10.493 0 19 8.507 " \
                    "19 19h2c0-11.598-9.402-21-21-21v2z"

      AGENT_RULES = [
        "href: makes the whole card a link; without it the card is a plain block. Never put another link or button in the card.",
        "with_preview holds the picture over the dashed grid (rows: and columns: set its lines, 4 by 4 by default) and is 228px tall.",
        "with_title, with_badge and with_description fill the footer; the description stops at three lines.",
        "chat_tail(side:, light:, class:) draws a speech-bubble tail inside a preview: place it with class: over a bubble's corner."
      ].freeze

      renders_one :preview, doc: "The picture area, 228px tall in the muted colour over a dashed grid; anything goes in it."
      renders_one :title, doc: "The footer's heading (title_tag:)."
      renders_one :badge, doc: "A small pill in the primary colour beside the title."
      renders_one :description, doc: "The muted paragraph under the title, clamped to three lines."

      option :href, :string, doc: "Makes the whole card a link to this address; without it the card is a plain block."
      option :rows, :integer, default: 4, doc: "How many rows the preview's dashed grid divides it into (one line fewer)."
      option :columns, :integer, default: 4, doc: "How many columns the preview's dashed grid divides it into (one line fewer)."
      option :title_tag, :symbol, default: :h3, doc: "The title's heading element."

      validates :title_tag, inclusion: { in: TITLE_TAGS }

      part "cult-ui-folded-card", "The card: clipped to the folded shape, centred and at most 24rem wide"
      part "cult-ui-folded-card-fold", "The square in the cut corner, in the muted colour with a border on its left and bottom"
      part "cult-ui-folded-card-link", "The card's surface: a link with href:, a block without"
      part "cult-ui-folded-card-border", "The one-pixel ring in the border colour that follows the folded shape"
      part "cult-ui-folded-card-preview", "The picture area, 228px tall"
      part "cult-ui-folded-card-grid", "The dashed lines behind the preview's content"
      part "cult-ui-folded-card-grid-rows", "The column of row slices"
      part "cult-ui-folded-card-grid-columns", "The row of column slices"
      part "cult-ui-folded-card-line-row", "One horizontal slice of the grid; all but the first have a dashed top edge"
      part "cult-ui-folded-card-line-column", "One vertical slice of the grid; all but the first have a dashed left edge"
      part "cult-ui-folded-card-footer", "The area under the preview, over a rule"
      part "cult-ui-folded-card-heading", "The row holding the title and the badge"
      part "cult-ui-folded-card-title", "The heading"
      part "cult-ui-folded-card-badge", "The pill beside the title"
      part "cult-ui-folded-card-description", "The muted paragraph"
      part "cult-ui-folded-card-tail", "A speech-bubble tail drawn by chat_tail"

      # Whether the footer has anything to show.
      # @api private
      def footer_parts? = title? || badge? || description?

      # The surface's element: an anchor with href:, a div without.
      # @api private
      def surface_tag = href.present? ? :a : :div

      # The surface's attributes: its address when it is a link.
      # @api private
      def surface_attributes = element_attributes(:link, href.present? ? { "href" => href } : {})

# The grid's lines: one box for each row and each column, all of them
# but the first drawn with a dashed edge, so they divide the preview.
# @api private
def grid_lines(count, axis)
  [ count.to_i, 1 ].max.times.map { element_tag(:div, "", **element_attributes(:"line_#{axis}")) }
end

      # A speech-bubble tail: +side+ is :left or :right (mirrored), +light+
      # fills it with the card colour (the muted colour when false), and
      # +class+ places it.
      def chat_tail(side: :left, light: true, **attrs)
        mirror = side.to_sym == :right ? "translate(24 0) scale(-1 1)" : nil
        shape = element_tag(:path, "", "d" => TAIL_FILL, "fill" => light ? "var(--card)" : "var(--muted)",
                                       "fill-rule" => "evenodd", "clip-rule" => "evenodd")
        outline = element_tag(:path, "", "d" => TAIL_STROKE, "fill" => "var(--border)")
        group = element_tag(:g, safe_join([ shape, outline ]), "transform" => mirror)
        element_tag(:svg, group,
                    **element_attributes(:tail, { "class" => css(:tail, class: attrs[:class]), "width" => 24, "height" => 24,
                                                  "viewBox" => "0 0 24 24", "fill" => "none",
                                                  "xmlns" => "http://www.w3.org/2000/svg",
                                                  "aria-hidden" => "true", "focusable" => "false" }))
      end
    end
  end
end
