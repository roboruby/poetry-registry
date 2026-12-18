# frozen_string_literal: true

module Community
  module AssistantUiElementsLinkPreview
    # A link preview card: an optional image, a row with the favicon (or the
    # site's initial) and site name, the title as the link, and a clamped
    # description. layout: "card" stacks the image over the text, "compact"
    # puts a small square image beside it. The title link stretches over the
    # whole card. The href passes through safe_href; an unsafe one leaves a
    # plain title. A broken image or favicon is hidden by the controller.
    #
    # Adapted from @assistant-ui/elements-link-preview (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_link_preview(href: url, title: "Ruby 3.4.0 Released", layout: "compact") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_link_preview

      SLOT = "assistant-ui-elements-link-preview"
      HREF = Community::AssistantUiElementsHrefHelper

      AGENT_RULES = [
        "layout: is \"card\" or \"compact\", as a string.",
        "href passes through safe_href; an unsafe one renders a span, not an anchor.",
        "image: and favicon: are URLs the host supplies; a broken one is hidden in the browser."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-link-preview" do
            register
          end
        end
      end

      option :href, :string, doc: "The link the card opens."
      # The href is read through safe_href (http, https and mailto links
      # only), so Poetry's script guard leaves it here.
      checks_its_addresses :href
      option :title, :string, doc: "The title; falls back to the host."
      option :description, :string, doc: "A short description, clamped to two lines."
      option :image, :string, doc: "An image URL."
      option :image_alt, :string, doc: "The image's alt text."
      option :site_name, :string, doc: "The site's name; falls back to the host."
      option :favicon, :string, doc: "A favicon URL; absent, the site's initial shows."
      option :layout, :string, default: "card", doc: "\"card\" or \"compact\"."

      part "assistant-ui-elements-link-preview", "The card", states: { "data-layout" => "card or compact" }
      part "assistant-ui-elements-link-preview-image", "The image frame"
      part "assistant-ui-elements-link-preview-favicon", "The favicon"
      part "assistant-ui-elements-link-preview-site-initial", "The site's initial"
      part "assistant-ui-elements-link-preview-site", "The site name"
      part "assistant-ui-elements-link-preview-title", "The title or link"
      part "assistant-ui-elements-link-preview-description", "The description"

      private

      def compact? = layout.to_s == "compact"
      def safe_url = @safe_url ||= HREF.safe_href(href)
      def host = @host ||= HREF.host_of(href)
      def site = site_name.nil? ? host : site_name
      def label = title.presence || host || safe_url || "Untitled link"
      def initial = site.present? ? site[0].upcase : "?"
    end
  end
end
