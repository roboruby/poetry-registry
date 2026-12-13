# frozen_string_literal: true

module Community
  module KiboUiBanner
    # A full-width banner on the primary colour: an optional icon in a
    # soft round chip, a message that takes the free width, an optional
    # action button and a close button. Pressing close hides the banner
    # and dispatches community--kibo-ui-banner:close; the page decides
    # what happens next. visible: sets whether it shows (a script that
    # writes the visible value shows or hides it with no event). inset:
    # rounds its corners for a banner that sits inside a layout.
    #
    # Focus is not moved when the banner closes: the browser lets it fall
    # to the page, and a host that wants it elsewhere does so in a
    # listener for the close event.
    #
    # Adapted from Kibo UI's banner (MIT, Copyright (c) 2023 — Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original's
    # Banner, BannerIcon, BannerTitle, BannerAction and BannerClose are one
    # component here: icon: names the icon, with_title and with_action are
    # slots, and closable: leaves out the close button.
    #
    # @example A banner with a message and an action
    #   <%= kibo_ui_banner(icon: :"circle-alert", action_href: "/status") do |banner| %>
    #     <% banner.with_title { "Scheduled maintenance tonight" } %>
    #     <% banner.with_action { "Learn more" } %>
    #   <% end %>
    # @example An inset banner in the destructive colour
    #   <div class="[--primary:var(--destructive)] [--primary-foreground:var(--background)]">
    #     <%= kibo_ui_banner(inset: true, icon: :"circle-alert") do |banner| %>
    #       <% banner.with_title { "Your card was declined" } %>
    #     <% end %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :kibo_ui_banner

      AGENT_RULES = [
        "with_title is the message and may hold <strong>; with_action is the action button's label, a real " \
        "link when action_href: is given and a plain button otherwise.",
        "Listen for community--kibo-ui-banner:close to know a person closed it; the banner then stays hidden " \
        "until its visible value is written again.",
        "A banner's colour is the primary pair: set --primary and --primary-foreground on a wrapper to " \
        "token values (var(--destructive), var(--background)), never raw colours."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--kibo-ui-banner" do
            register
            value :visible
          end
        end
        on :close do
          controller :"community--kibo-ui-banner" do
            action :close, on: :click
          end
        end
      end

      option :visible, :boolean, default: true, doc: "Whether the banner shows; false renders it hidden."
      option :inset, :boolean, default: false, doc: "Rounds the banner's corners, for one set inside a layout."
      option :icon, :symbol, format: :"icon-name", doc: "A Lucide icon name for the round chip at the start; none when blank."
      option :action_href, :string, doc: "Makes the action a real link to this address."
      option :closable, :boolean, default: true, doc: "Shows the close button."
      option :close_label, :string, doc: "The close button's accessible name; \"Close banner\" when blank."

      renders_one :title, doc: "The message, taking the free width; it may hold <strong>."
      renders_one :action, doc: "The action button's label."

      part "kibo-ui-banner", "The banner itself",
           states: { "data-inset" => "set when inset" }
      part "kibo-ui-banner-icon", "The round chip holding the icon, when icon: is given"
      part "kibo-ui-banner-title", "The message, when with_title is given"
      part "kibo-ui-banner-action", "The action button or link, when with_action is given"
      part "kibo-ui-banner-close", "The close button, unless closable: is false"

      # The root: hidden until visible, rounded when inset.
      def root_attributes
        own = {}
        own["data-inset"] = "" if inset
        own["hidden"] = true unless visible
        super(own)
      end

      private

      def banner_icon = render(Poetry::Ui::Icon::Component.new(name: icon, width: 16, height: 16))
      def close_icon = render(Poetry::Ui::Icon::Component.new(name: :x, width: 18, height: 18))

      def close_name = close_label.presence || t("community.kibo_ui_banner.close", default: "Close banner")

      def action_button
        Poetry::Ui::Button::Component.new(
          { variant: :outline, size: :sm, href: action_href.presence }.compact
            .merge(element_attributes(:action, { "class" => css(:button) }))
        )
      end

      def close_button
        Poetry::Ui::Button::Component.new(
          { variant: :ghost, size: :icon, label: close_name }
            .merge(element_attributes(:close, { "class" => css(:button) }))
        )
      end
    end
  end
end
