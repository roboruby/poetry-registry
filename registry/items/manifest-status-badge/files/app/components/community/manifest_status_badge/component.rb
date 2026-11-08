# frozen_string_literal: true

module Community
  module ManifestStatusBadge
    # A rounded status pill with an icon: success, pending, processing,
    # warning, error, shipped, delivered or cancelled. Most states are muted,
    # error is destructive and delivered is filled. Processing spins its icon
    # unless the visitor prefers reduced motion.
    #
    # Adapted from Manifest UI's status-badge (MIT, Copyright (c) 2026
    # MNFST, Inc), https://github.com/mnfst/manifest.
    #
    # @example A shipped order
    #   <%= manifest_status_badge(status: :shipped) %>
    # @example A custom label, small, no icon
    #   <%= manifest_status_badge(status: :pending, label: "Awaiting payment", size: :sm, icon: false) %>
    class Component < Poetry::Core::Component
      helper :manifest_status_badge

      STATUSES = {
        success: { icon: :check, label: "Success" },
        pending: { icon: :clock, label: "Pending" },
        processing: { icon: :"loader-circle", label: "Processing" },
        warning: { icon: :"circle-alert", label: "Warning" },
        error: { icon: :"circle-x", label: "Error" },
        shipped: { icon: :truck, label: "Shipped" },
        delivered: { icon: :check, label: "Delivered" },
        cancelled: { icon: :"circle-x", label: "Cancelled" }
      }.freeze
      SIZES = %i[sm md lg].freeze

      AGENT_RULES = [
        "status: picks the state, its icon and default label; label: overrides only the text.",
        "icon: false hides the icon; size: is :sm, :md or :lg."
      ].freeze

      option :status, :symbol, default: :pending, doc: "The state: success, pending, processing, warning, error, shipped, delivered or cancelled."
      option :label, :string, doc: "Text that replaces the status's default label."
      option :icon, :boolean, default: true, doc: "Whether to show the status icon."
      option :size, :symbol, default: :md, doc: "The pill size: sm, md or lg."

      validates :status, inclusion: { in: STATUSES.keys }
      validates :size, inclusion: { in: SIZES }

      part "manifest-status-badge", "The status pill"

      private

      def config = STATUSES.fetch(status)

      def text = label.presence || config[:label]

      def icon_class = class_names(css(:"icon_#{size}"), status == :processing && css(:spin))
    end
  end
end
