# frozen_string_literal: true

module Community
  module KiboUiGlimpse
    # A link that shows a preview card of its destination when hovered or
    # focused: an image, a one-line title and a two-line description. The
    # link is a real anchor (Poetry's HoverCard trigger), so the preview is
    # enrichment over a destination the keyboard and touch can reach. The
    # card's text comes in as options; Community::KiboUiGlimpse::Metadata
    # reads it from a page when a host wants it fetched.
    #
    # Adapted from Kibo UI's glimpse (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original's
    # Glimpse, GlimpseTrigger, GlimpseContent, GlimpseImage, GlimpseTitle and
    # GlimpseDescription are one component here: the block is the link's
    # text, and the card's three parts are options.
    #
    # @example A link with its preview
    #   <%= kibo_ui_glimpse(href: "https://github.com/rails/rails",
    #                       title: "rails/rails",
    #                       description: "Ruby on Rails",
    #                       image: "https://example.com/rails.png") { "Rails" } %>
    # @example A preview read from the page, cached by the host
    #   <% page = Rails.cache.fetch(["glimpse", url], expires_in: 1.day) { Community::KiboUiGlimpse::Metadata.fetch(url) } || {} %>
    #   <%= kibo_ui_glimpse(href: url, **page.slice(:title, :description, :image)) { "Read more" } %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_glimpse

      AGENT_RULES = [
        "The block is the link's text; href: is the destination and is required, because the card is pointer-only " \
        "enrichment and everything in it must exist there.",
        "title:, description: and image: are the card's content; leave one out and its line is not drawn. " \
        "Fetch them with Community::KiboUiGlimpse::Metadata.fetch(url) in a controller and cache the answer."
      ].freeze

      option :href, :string, required: true, doc: "The link's destination; the card previews it."
      option :title, :string, doc: "The card's heading, one line."
      option :description, :string, doc: "The card's text, two lines at most."
      option :image, :string, doc: "The card's image address, drawn at 120:63."
      option :image_alt, :string, default: "", doc: "The image's text alternative; empty when it only decorates."
      option :open_delay, :integer, default: 0, doc: "Milliseconds the pointer rests on the link before the card opens."
      option :close_delay, :integer, default: 0, doc: "Milliseconds before the card closes after the pointer leaves."
      option :open, :boolean, default: false, doc: "Renders the card already open."
      option :trigger_class, :string, doc: "Classes for the link."
      option :content_class, :string, doc: "Classes for the card; w-80 is its width."
      option :image_class, :string, doc: "Classes for the image."
      option :title_class, :string, doc: "Classes for the title."
      option :description_class, :string, doc: "Classes for the description."

      part "kibo-ui-glimpse", "The inline wrapper around the link and its card"
      part "kibo-ui-glimpse-image", "The card's image, when image: is given"
      part "kibo-ui-glimpse-title", "The card's heading, when title: is given"
      part "kibo-ui-glimpse-description", "The card's text, when description: is given"

      private

      # The composed HoverCard, wearing this component's root markup.
      def hover_card
        Poetry::Ui::HoverCard::Component.new(
          { open_delay:, close_delay:, open:, content_class: classnames("w-80", content_class) }
            .merge(root_attributes.except("data-component"))
        )
      end

      def trigger_classes
        classnames(css(:trigger), trigger_class)
      end

      def image_attributes
        element_attributes(:image, { "src" => image, "alt" => image_alt, "class" => classnames(css(:image), image_class) })
      end

      def title_attributes
        element_attributes(:title, { "class" => classnames(css(:title), title_class) })
      end

      def description_attributes
        element_attributes(:description, { "class" => classnames(css(:description), description_class) })
      end
    end
  end
end
