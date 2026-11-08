# frozen_string_literal: true

module Community
  module ManifestEventCard
    # An event card in four layouts: default, compact, horizontal and covered.
    # Shows a cover image, category, signal badge, date, venue, vibe tags, price
    # and organizer rating. The original's onClick becomes url:, which makes the
    # whole card a link.
    #
    # Adapted from manifest/event-card (MIT, Copyright (c) 2026 MNFST, Inc),
    # https://github.com/mnfst/manifest.
    #
    # @example
    #   <%= manifest_event_card(title: "NEON Vol. 9", category: "Music", venue: "Echoplex",
    #                           date_time: "Tonight 9:00 PM", price_range: "$45 - $150") %>
    class Component < Poetry::Core::Component
      helper :manifest_event_card

      SIGNALS = {
        "going-fast" => [ "Going Fast", "flame" ],
        "popular" => [ "Popular", "trending-up" ],
        "just-added" => [ "Just Added", "sparkles" ],
        "sales-end-soon" => [ "Sales End Soon", "timer" ],
        "few-tickets-left" => [ "Few Tickets Left", "ticket" ],
        "canceled" => [ "Canceled", "x-circle" ],
        "ended" => [ "Ended", "calendar-x" ],
        "postponed" => [ "Postponed", "circle-pause" ]
      }.freeze

SIGNAL_TONES = {
  "going-fast" => :warning, "few-tickets-left" => :warning, "postponed" => :warning,
  "popular" => :success, "just-added" => :info, "sales-end-soon" => :danger,
  "canceled" => :muted, "ended" => :muted
}.freeze

AGENT_RULES = [
        "url: replaces the original's onClick; with it the whole card is an anchor, without it a plain div.",
        "event_signal: is one of going-fast, popular, just-added, sales-end-soon, few-tickets-left, canceled, ended, postponed."
      ].freeze

      option :variant, :string, default: "default", values: %w[default compact horizontal covered], doc: "The card layout."
      option :title, :string, doc: "The event's title."
      option :category, :string, doc: "The category label."
      option :venue, :string, doc: "The venue name."
      option :neighborhood, :string, doc: "The neighborhood, shown after the venue."
      option :city, :string, doc: "The city, shown before the venue in the horizontal layout."
      option :date_time, :string, doc: "The date and time, as text."
      option :price_range, :string, doc: "The price, as text."
      option :image, :string, doc: "The cover image address."
      option :vibe_tags, ActiveModel::Type::Value.new, default: [], doc: "A list of vibe tag strings."
      option :event_signal, :string, doc: "The signal badge key."
      option :organizer_rating, :float, doc: "The organizer's rating."
      option :review_count, :integer, doc: "How many reviews the rating has (default layout)."
      option :url, :string, doc: "Where the card goes when pressed."
      option :show_signal, :boolean, default: true, doc: "Whether to show the signal badge."
      option :show_tags, :boolean, default: true, doc: "Whether to show vibe tags."
      option :show_rating, :boolean, default: true, doc: "Whether to show the organizer rating."

      part "manifest-event-card", "The card"
      part "manifest-event-card-signal", "The signal badge"

      private

      def variant_key = variant.to_s.presence_in(%w[compact horizontal covered]) || "default"

      def tags(limit) = Array(vibe_tags).first(limit)

      def signal = (SIGNALS[event_signal.to_s] if show_signal)

      def rating? = show_rating && organizer_rating.present?

      def rating_text = organizer_rating.to_s.sub(/\.0\z/, "")

      def formatted_reviews = review_count.to_s.reverse.scan(/\d{1,3}/).join(",").reverse

      def aria_label
        [ title, category.presence && "#{category} event", venue.presence && "at #{venue}", date_time, price_range ].select(&:present?).join(", ")
      end

      def card_attributes(classes)
        attrs = { class: classes, "aria-label": aria_label, data: { slot: "manifest-event-card", variant: variant_key } }
        url.present? ? attrs.merge(href: url) : attrs
      end

      def card_tag = url.present? ? :a : :div

      def signal_badge
        label, icon = signal
        tone = SIGNAL_TONES[event_signal.to_s]
        content_tag(:span, class: css(:"badge_#{tone}"), data: { slot: "manifest-event-card-signal" }) do
          render(Poetry::Ui::Icon::Component.new(name: icon.to_sym, class: "size-3")) + label
        end
      end

      def city_venue = [ city.presence, venue.presence ].compact.join(" · ")
    end
  end
end
