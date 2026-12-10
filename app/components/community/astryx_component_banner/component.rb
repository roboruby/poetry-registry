# frozen_string_literal: true

module Community
  module AstryxComponentBanner
    # A persistent status message: a header tinted for its status (info,
    # success, warning or error) with the status glyph, a title and an
    # optional description, the host's actions at its end, and optionally a
    # dismiss button. Content given in the block sits in a card-coloured
    # area under the header, behind a chevron that shows and hides it
    # (closed until open: true), or always shown with collapsible: false.
    # Dismiss removes the banner and hands focus back to where it came
    # from; the status colours are the theme's status tokens.
    #
    # Adapted from Astryx's Banner (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Banner/Banner.tsx
    # at v0.7.22. The original's onDismiss and onOpenChange callbacks are
    # the dismiss and toggle events its controller dispatches.
    #
    # @example A warning with an action, a dismiss button and details shown
    #   <%= astryx_component_banner(status: :warning, title: "Configuration changes detected",
    #                               description: "Review the changes before they take effect.",
    #                               dismissible: true, open: true) do |banner| %>
    #     <% banner.with_end_content { poetry_button(variant: :secondary, size: :sm) { "Review" } } %>
    #     <p>Authentication method updated</p>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_banner

      STATUSES = %i[info success warning error].freeze
      CONTAINERS = %i[card section].freeze
      ELEVATIONS = %i[none low med high].freeze
      # The original's status glyphs, by their Lucide names.
      GLYPHS = { info: :info, success: :"circle-check", warning: :"triangle-alert", error: :"circle-x" }.freeze

      AGENT_RULES = [
        "status: (info, success, warning, error) sets the colour and glyph only; say the status in the title too.",
        "Content in the block sits behind a chevron, closed until open: true; collapsible: false keeps it shown.",
        "with_end_content holds the host's actions (a poetry_button with variant: :secondary, size: :sm).",
        "dismissible: true adds a dismiss button that removes the banner and dispatches " \
        "community--astryx-component-banner:dismiss; record it on the server if it must stay gone.",
        "urgent: true makes the title and description an alert (role=alert) for a message to act on now."
      ].freeze

      renders_one :icon, doc: "Replaces the status glyph (decorative: hidden from assistive tech)."
      renders_one :end_content, doc: "The host's actions, at the end of the header; wraps below the text when narrow."

      use_stimulus do
        on :root do
          controller :"community--astryx-component-banner", if: :interactive? do
            register
            value :expand_label, from: :expand_text
            value :collapse_label, from: :collapse_text
          end
          controller(:state, if: :toggle?) { register }
        end
        on :toggle do
          controller :state do
            target :trigger
            action :toggle, on: :click
          end
          controller(:"community--astryx-component-banner") { target :toggle }
        end
        on :tip do
          controller(:"community--astryx-component-banner") { target :tip }
        end
        on :dismiss do
          controller(:"community--astryx-component-banner") { action :dismiss, on: :click }
        end
        on :content do
          controller(:state, if: :toggle?) { target :content }
        end
      end

      style :status, default: :info, required: true, variants: STATUSES,
                     doc: "The tint and glyph: info, success, warning or error."
      style :container, default: :card, variants: CONTAINERS,
                        doc: "card is rounded; section is square, for a banner across a page."
      style :elevation, default: :none, variants: ELEVATIONS,
                        doc: "The resting shadow: none, low, med or high, for a banner floating over content."

      option :title, :string, required: true, doc: "The message."
      option :description, :string, doc: "A line of detail under the title."
      option :dismissible, :boolean, default: false, doc: "Adds a dismiss button that removes the banner."
      option :dismiss_label, :string,
             doc: "The dismiss button's name and tooltip; by default its tooltip is Dismiss and its name Dismiss and the title."
      option :collapsible, :boolean, default: true,
                                     doc: "Puts the content behind a chevron in the header; false keeps it shown."
      option :open, :boolean, default: false, doc: "Renders the collapsible content open."
      option :urgent, :boolean, default: false,
                                doc: "Makes the title and description an alert (role=alert), announced at once."

      part "astryx-component-banner", "The frame: the header and the content area, and the shadow when elevated",
           states: {
             "data-status" => { condition: "always", values: STATUSES.map(&:to_s) },
             "data-container" => { condition: "always", values: CONTAINERS.map(&:to_s) },
             "data-elevation" => { condition: "always", values: ELEVATIONS.map(&:to_s) },
             "data-open" => "its content is shown (written by the state controller while collapsible)",
             "data-closed" => "its content is hidden behind the chevron"
           }
      part "astryx-component-banner-header", "The tinted row: glyph, message, end area"
      part "astryx-component-banner-icon", "The wrapper of a glyph given with with_icon"
      part "astryx-component-banner-message", "The title and description; role=alert when urgent"
      part "astryx-component-banner-title", "The title"
      part "astryx-component-banner-description", "The description"
      part "astryx-component-banner-end", "The actions, the chevron and the dismiss button"
      part "astryx-component-banner-tip", "The chevron's tooltip text, which follows its name"
      part "astryx-component-banner-content", "The card-coloured area under the header"

      # The root's attributes: its status, container and elevation, and
      # whether its content shows.
      def root_attributes
        attrs = { "data-status" => status, "data-container" => container, "data-elevation" => elevation }
        attrs[open_shown? ? "data-open" : "data-closed"] = "" if body?
        super(attrs)
      end

      private

      # Whether the block left markup beside its slots.
      def body?
        @body = content.to_s.strip.present? if @body.nil?
        @body
      end

      # A chevron shows only for content that collapses.
      def toggle? = collapsible && body?
      def open_shown? = !toggle? || open
      def interactive? = toggle? || dismissible
      def end_area? = end_content? || dismissible || toggle?

      # Title alone beside actions: the header centres its row.
      def centered? = description.blank? && (end_content? || dismissible)

      def glyph = GLYPHS.fetch(status)
      def content_id = @content_id ||= "#{poetry_instance_id("astryx-component-banner")}-content"

      def expand_text = t("community.astryx_component_banner.expand", default: "Expand")
      def collapse_text = t("community.astryx_component_banner.collapse", default: "Collapse")
      def toggle_text = open ? collapse_text : expand_text
      def dismiss_tip = dismiss_label.presence || t("community.astryx_component_banner.dismiss", default: "Dismiss")

      # Names the banner it closes, so stacked banners differ.
      def dismiss_name
        dismiss_label.presence || t("community.astryx_component_banner.dismiss_titled", dismiss: dismiss_tip, title: title,
                                                                                         default: "%{dismiss} %{title}")
      end

      def header_attributes = element_attributes(:header, { "data-centered" => (centered? ? "" : nil) })
      def message_attributes = element_attributes(:message, { "role" => (urgent ? "alert" : nil), "data-wraps" => (end_content? ? "" : nil) })

      def content_attributes
        attrs = { "id" => content_id }
        attrs["hidden"] = true unless open_shown?
        element_attributes(:content, attrs)
      end

      # A ghost icon button with the original's tooltip: the chevron or the
      # dismiss, wired by +part+ and carrying +attrs+.
      def control(part, label:, tip:, glyph:, **attrs)
        wiring = stimulus_attributes_for(part)
        data = wiring.select { |key, _| key.start_with?("data-") }.transform_keys { _1.delete_prefix("data-") }
        tooltip = Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200,
                                                     content_class: "astryx-component-tooltip")
        render(tooltip) do |bubble|
          bubble.with_trigger(variant: :ghost, size: :"icon-sm", label: label, class: css(:control), data: data, **attrs) do
            render Poetry::Ui::Icon::Component.new(name: glyph)
          end
          tip
        end
      end

      def toggle_button
        tip = element_tag(:span, toggle_text, **element_attributes(:tip))
        control(:toggle, label: toggle_text, tip: tip, glyph: :"chevron-down",
                         "aria-expanded": open.to_s, "aria-controls": content_id)
      end

      def dismiss_button = control(:dismiss, label: dismiss_name, tip: dismiss_tip, glyph: :x)
    end
  end
end
