# frozen_string_literal: true

module Community
  module ManifestEventConfirmation
    # An event booking confirmation: a success header with the order number,
    # the event title, where the tickets went, the date and location, an
    # organizer follow card and a row of share buttons. Callbacks in the
    # original become addresses (view_tickets_url:, follow_url:, share_urls:).
    #
    # Adapted from manifest/event-confirmation (MIT, Copyright (c) 2026 MNFST,
    # Inc), https://github.com/mnfst/manifest.
    #
    # @example
    #   <%= manifest_event_confirmation(order_number: "EVT-12345", event_title: "Summer Music Festival",
    #                                   ticket_count: 2, recipient_email: "customer@example.com") %>
    class Component < Poetry::Core::Component
      helper :manifest_event_confirmation

      SHARES = [
        [ :facebook, nil, "Share on Facebook" ],
        [ :messenger, "message-circle", "Share on Messenger" ],
        [ :twitter, nil, "Share on Twitter" ],
        [ :email, "mail", "Share via Email" ]
      ].freeze

      AGENT_RULES = [
        "view_tickets_url:, follow_url: and share_urls: (keys facebook, messenger, twitter, email) are the addresses the original's callbacks become."
      ].freeze

      option :order_number, :string, doc: "The order or confirmation number."
      option :event_title, :string, doc: "The event's title."
      option :ticket_count, :integer, default: 1, doc: "How many tickets were bought."
      option :recipient_email, :string, doc: "Where the tickets were sent."
      option :event_date, :string, doc: "The date and time, as text."
      option :event_location, :string, doc: "The event's location."
      option :organizer, ActiveModel::Type::Value.new, doc: "The organizer as { name:, image: }; image is optional."
      option :view_tickets_url, :string, doc: "Where Take me to my tickets goes."
      option :follow_url, :string, doc: "Where Follow goes."
      option :share_urls, ActiveModel::Type::Value.new, default: {}, doc: "Share addresses keyed facebook, messenger, twitter, email."

      part "manifest-event-confirmation", "The card"
      part "manifest-event-confirmation-details", "The event title and the ticket, date and location columns"
      part "manifest-event-confirmation-organizer", "The organizer follow card"
      part "manifest-event-confirmation-share", "The row of share buttons"

      private

      def organizer_info
        return if organizer.blank?
        info = organizer.to_h.with_indifferent_access
        info if info[:name].present?
      end

      def shares = SHARES

      # Lucide dropped its brand icons, so the two brand marks are kept as paths here.
      BRAND_PATHS = {
        facebook: "M18 2h-3a5 5 0 0 0-5 5v3H7v4h3v8h4v-8h3l1-4h-4V7a1 1 0 0 1 1-1h3z",
        twitter: "M22 4s-.7 2.1-2 3.4c1.6 10-9.4 17.3-18 11.6 2.2.1 4.4-.6 6-2C3 15.5.5 9.6 3 5c2.2 2.6 5.6 4.1 9 4-.9-4.2 4-6.6 7-3.8 1.1 0 3-1.2 3-1.2z"
      }.freeze

      def share_url(key) = share_urls.to_h.with_indifferent_access[key]

      def link_options(url) = url.present? ? { tag: :a, href: url } : {}
    end
  end
end
