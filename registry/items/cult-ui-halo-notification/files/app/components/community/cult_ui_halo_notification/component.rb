# frozen_string_literal: true

module Community
  module CultUiHaloNotification
    # A notification on a halo card: a title and a description over a
    # frosted surface on an animated gradient rim, in one of three rim
    # palettes (default, success, destructive). It slides 12px and fades in
    # from below (or above) while its words fade in glyph by glyph, the
    # description a little after the title; a screen reader reads each line
    # whole. With dismissible: an X button plays the exit, hides the
    # notification and dispatches community--cult-ui-halo-notification:dismiss,
    # and the card lights while the pointer is over it or focus is inside
    # it, a light running along its rim. Each message is a live region,
    # polite (status) or assertive (alert).
    #
    # Messages given with with_message come after the first; a button with
    # commandfor: the notification's id steps through them (command:
    # "--next"), shows it (--show), hides it (--hide) or flips the side it
    # slides from (--slide), each playing the exit before the entrance, as
    # the original does when its message or side changes. An element with
    # data-cult-ui-halo-notification-for: the id and
    # data-cult-ui-halo-notification-side: "bottom" or "top" is shown only
    # while the notification slides from that side.
    #
    # Adapted from cult-ui's halo-notification (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # is a React surface for a parent's presence animation; here the server
    # renders the notification and the controller plays its exit.
    #
    # @example A status a person can dismiss
    #   <%= cult_ui_halo_notification(title: "Saved to workspace",
    #                                 description: "Your changes are synced.", dismissible: true) %>
    #
    # @example An alert in the destructive palette, sliding from the top
    #   <%= cult_ui_halo_notification(title: "Connection lost", description: "We will retry automatically.",
    #                                 politeness: :alert, rim_variant: :destructive, slide_from: :top) %>
    #
    # @example Messages a button steps through
    #   <%= poetry_button(command: "--next", commandfor: "sync-notice") { "Next message" } %>
    #   <%= cult_ui_halo_notification(id: "sync-notice", title: "Saved", dismissible: true) do |notification| %>
    #     <% notification.with_message(title: "Copied to clipboard", rim_variant: :success) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_notification

      CONTROLLER = :"community--cult-ui-halo-notification"
      POLITENESS = %i[status alert].freeze
      RIM_VARIANTS = %i[default success destructive].freeze
      SIDES = %i[bottom top].freeze
      # The glyphs' fade: one every 18 ms, each over 160 ms. The description
      # starts after 0.35 of the title's run.
      GLYPH_STAGGER = 0.018
      GLYPH_DURATION = 0.16
      BODY_LAG = 0.35

      AGENT_RULES = [
        "title: is required (or at least one with_message); description: is the muted line under it.",
        "politeness: :status for updates a person can read when ready, :alert for urgent ones; rim_variant: :success " \
        "or :destructive colours the rim to match.",
        "dismissible: true shows the X, which hides the notification and dispatches " \
        "community--cult-ui-halo-notification:dismiss (cancel it to keep the notification).",
        "Give the notification an id: when buttons command it (commandfor: the id, command: \"--next\", \"--show\", " \
        "\"--hide\" or \"--slide\")."
      ].freeze

      renders_many :messages, doc: "A message after the first, shown by a --next command: title:, description:, " \
                                   "politeness: (:status or :alert) and rim_variant: as on the notification.",
                              renders: lambda { |title:, description: nil, politeness: :status, rim_variant: :default|
                                message_entries << { title: title, description: description,
                                                     politeness: politeness, rim_variant: rim_variant }
                                nil
                              }

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :command, on: :command
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :message do
          controller(CONTROLLER) { target :message }
        end
        on :dismiss do
          controller(CONTROLLER) { action :dismiss, on: :click }
        end
      end

      option :title, :string, doc: "The first message's title, spelled in glyph by glyph."
      option :description, :string, doc: "The first message's description, under the title."
      option :politeness, :symbol, default: :status,
                                   doc: "status (role status, polite) or alert (role alert, assertive)."
      option :rim_variant, :symbol, default: :default,
                                    doc: "The rim's palette: default (pink, violet and blue), success (greens) or " \
                                         "destructive (reds)."
      option :dismissible, :boolean, default: false,
                                     doc: "Shows the dismiss button; the card then lights on hover and focus, a " \
                                          "light running along its rim."
      option :slide_from, :symbol, default: :bottom, doc: "The edge it slides in from and out to: bottom or top."
      option :translucent, :boolean, default: true,
                                     doc: "A frosted surface the rim shows through; false paints it solid in the card colour."
      option :open, :boolean, default: true, doc: "false renders it hidden until a --show or --next command."

      part "cult-ui-halo-notification", "The sliding root; the controller rides here",
           states: {
             "data-slide-from" => { condition: "always - the side it enters from and leaves to", values: %w[bottom top] },
             "data-closed" => "while the exit plays, set by the controller"
           }
      part "cult-ui-halo-notification-message", "One message: a live region round its card, hidden unless shown"
      part "cult-ui-halo-notification-card", "The card, a group named Notification or Alert",
           states: {
             "data-rim-variant" => { condition: "always - the message's rim_variant", values: RIM_VARIANTS.map(&:to_s) },
             "data-interactive" => { condition: "always - dismissible:", values: %w[true false] },
             "data-translucent" => { condition: "always - translucent:", values: %w[true false] }
           }
      part "cult-ui-halo-notification-frame", "The 1px frame the rim shows through"
      part "cult-ui-halo-notification-rim", "The rim layer, clipped to the frame's corners"
      part "cult-ui-halo-notification-glow", "The rim's bottom 58%: its opacity rises while the card is lit"
      part "cult-ui-halo-notification-blob-primary", "The widest blob, travelling over 6 seconds"
      part "cult-ui-halo-notification-blob-secondary", "The second blob, travelling over 5 seconds"
      part "cult-ui-halo-notification-blob-tertiary", "The third blob, travelling over 4 seconds"
      part "cult-ui-halo-notification-surface", "The surface holding the words and the dismiss button"
      part "cult-ui-halo-notification-trail", "The light along the rim, rendered when dismissible:"
      part "cult-ui-halo-notification-trail-band", "The band the light shows in, masked to the frame's border"
      part "cult-ui-halo-notification-trail-bloom", "The light's soft bloom"
      part "cult-ui-halo-notification-trail-bloom-fill", "The bloom's gradient"
      part "cult-ui-halo-notification-trail-core", "The light's brighter core"
      part "cult-ui-halo-notification-trail-core-fill", "The core's gradient"
      part "cult-ui-halo-notification-row", "The words beside the dismiss button"
      part "cult-ui-halo-notification-text", "The title over the description"
      part "cult-ui-halo-notification-title", "The title"
      part "cult-ui-halo-notification-description", "The description"
      part "cult-ui-halo-notification-words", "A line's whole text, for screen readers"
      part "cult-ui-halo-notification-letters", "A line's glyphs, hidden from screen readers"
      part "cult-ui-halo-notification-glyph", "One glyph, fading in after the ones before it"

      # Raises for a palette, a politeness or a side the notification lacks,
      # and when there is no message to show.
      def before_render
        content
        raise ArgumentError, "CultUiHaloNotification needs title: or a with_message" if messages_to_show.empty?
        raise ArgumentError, "CultUiHaloNotification slide_from: is :bottom or :top" unless SIDES.include?(slide_from&.to_sym)

        messages_to_show.each do |message|
          unless POLITENESS.include?(message[:politeness])
            raise ArgumentError, "CultUiHaloNotification politeness: is :status or :alert"
          end
          unless RIM_VARIANTS.include?(message[:rim_variant])
            raise ArgumentError, "CultUiHaloNotification rim_variant: is :default, :success or :destructive"
          end
        end
      end

      # The root: hidden when rendered closed, with the side it slides from.
      def root_attributes
        super("data-slide-from" => slide_from.to_s, "hidden" => (true unless open))
      end

      # Every message, the first shown and the rest hidden.
      def messages_to_show
        @messages_to_show ||= begin
          first = { title: title, description: description, politeness: politeness, rim_variant: rim_variant }
          list = title.present? ? [ first ] : []
          (list + message_entries).map do |message|
            message.merge(politeness: message[:politeness]&.to_sym, rim_variant: message[:rim_variant]&.to_sym)
          end
        end
      end

      private

      def message_entries = (@message_entries ||= [])

      def message_attributes(message, index)
        alert = message[:politeness] == :alert
        element_attributes(:message, { "role" => alert ? "alert" : "status", "aria-live" => alert ? "assertive" : "polite",
                                       "hidden" => (true unless index.zero?) })
      end

      def card_attributes(message)
        name = if message[:politeness] == :alert
          t("community.cult_ui_halo_notification.alert", default: "Alert")
        else
          t("community.cult_ui_halo_notification.notification", default: "Notification")
        end
        element_attributes(:card, { "role" => "group", "aria-label" => name, "data-rim-variant" => message[:rim_variant].to_s,
                                    "data-interactive" => dismissible.to_s, "data-translucent" => translucent.to_s })
      end

      def surface_attributes
        element_attributes(:surface, {
          "class" => classnames(css(:surface), (css(:surface_translucent) if translucent),
                                (css(:surface_interactive) if dismissible))
        })
      end

      # The rim's layer of three blobs.
      def rim
        blobs = %i[blob_primary blob_secondary blob_tertiary].map { element_tag(:div, "", **element_attributes(_1)) }
        element_tag(:div, element_tag(:div, safe_join(blobs), **element_attributes(:glow)),
                    **element_attributes(:rim, { "aria-hidden" => "true" }))
      end

      def trail
        lights = %i[bloom core].map do |name|
          element_tag(:div, element_tag(:div, "", **element_attributes(:"trail_#{name}_fill")), **element_attributes(:"trail_#{name}"))
        end
        element_tag(:div, element_tag(:div, safe_join(lights), **element_attributes(:trail_band)),
                    **element_attributes(:trail, { "aria-hidden" => "true" }))
      end

      # A line: its whole text for screen readers, and its glyphs, each
      # fading in after the ones before it, from +start+ seconds. No
      # whitespace between the spans: it would print as spaces.
      def line(part, text, start = 0)
        glyphs = text.to_s.each_char.with_index.map do |char, index|
          delay = start + (index * GLYPH_STAGGER)
          element_tag(:span, char, **element_attributes(:glyph, delay.zero? ? {} : { "style" => "animation-delay: #{seconds(delay)}" }))
        end
        element_tag(:p, safe_join([
                                    element_tag(:span, text, **element_attributes(:words)),
                                    element_tag(:span, safe_join(glyphs), **element_attributes(:letters, { "aria-hidden" => "true" }))
                                  ]), **element_attributes(part))
      end

      # When the description starts: 0.35 of the title's run, the last
      # glyph's delay plus its fade.
      def description_start(title)
        return 0 if title.to_s.empty?

        ((title.to_s.length - 1) * GLYPH_STAGGER + GLYPH_DURATION) * BODY_LAG
      end

      def seconds(value) = "#{value.round(4)}s"

      def dismiss_button
        label = t("community.cult_ui_halo_notification.dismiss", default: "Dismiss notification")
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :icon, label: label, class: css(:dismiss),
                                                 **stimulus_attributes_for(:dismiss))) do
          render Poetry::Ui::Icon::Component.new(name: :x, class: css(:dismiss_icon))
        end
      end
    end
  end
end
