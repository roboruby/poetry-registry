# frozen_string_literal: true

module Community
  module KiboUiAnnouncement
    # A pill-shaped announcement: Poetry's Badge, rounded full with a soft
    # shadow that deepens on hover, holding an optional tag (a smaller pill
    # tucked against its start) and a title line that carries a trailing
    # icon. themed: suits it to a tinted badge: the border fades to a
    # whisper of the foreground and the tag lightens over the tint.
    #
    # Adapted from Kibo UI's announcement (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original's
    # Announcement, AnnouncementTag and AnnouncementTitle are one component
    # here, the tag and the title its slots.
    #
    # @example A tagged announcement linking to the changelog
    #   <%= kibo_ui_announcement(href: changelog_path) do |announcement| %>
    #     <% announcement.with_tag { "Latest update" } %>
    #     <% announcement.with_title do %>
    #       New feature added
    #       <%= poetry_icon(name: :"arrow-up-right", class: "size-4 shrink-0 text-muted-foreground") %>
    #     <% end %>
    #   <% end %>
    # @example A themed status announcement
    #   <%= kibo_ui_announcement(variant: :warning, themed: true) do |announcement| %>
    #     <% announcement.with_tag { "Warning" } %>
    #     <% announcement.with_title { "Approaching your limit" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_announcement

      # The Badge's variants, passed through to it.
      VARIANTS = Poetry::Ui::Badge::Component::VARIANTS

      AGENT_RULES = [
        "with_tag is the short leading label (Latest update, Error); with_title is the line after it, with a " \
        "trailing poetry_icon(name: :\"arrow-up-right\", class: \"size-4 shrink-0 text-muted-foreground\") in its block.",
        "href: makes the whole announcement a real link; without it the announcement is a label.",
        "A status announcement is variant: :destructive, :success, :warning or :info with themed: true; " \
        "the variant names the intent, never a colour preference."
      ].freeze

      renders_one :tag, doc: "The leading pill, tucked against the start: a short label such as Latest update."
      renders_one :title, doc: "The line after the tag: the message, then a trailing poetry_icon in the same block."

      style :variant, default: :outline, required: true, variants: VARIANTS,
                      doc: "The Badge's variant. outline, ghost and link sit on the page's background; the others keep " \
                           "the Badge's own fill (destructive, success, warning and info are the soft status tints)."
      style :themed, variants: :boolean, default: false,
                     doc: "For a tinted announcement: the border fades to the foreground at 5% and the tag sits on the " \
                          "background at 60% over the tint."

      option :href, :string, doc: "Renders the announcement as a real link, its hover shadow the affordance."

      part "kibo-ui-announcement", "The Badge itself, a span or a link with href:",
           states: {
             "data-variant" => { condition: "always - the Badge's variant", values: VARIANTS.map(&:to_s) },
             "data-themed" => { condition: "always - themed:", values: %w[true false] }
           }
      part "kibo-ui-announcement-tag", "The leading pill, when with_tag is given"
      part "kibo-ui-announcement-title", "The message and its trailing icon, when with_title is given"

      # The root's attributes: the themed state over the core default.
      def root_attributes
        super("data-themed" => themed.to_s)
      end

      private

      # The composed Badge, wearing this component's root markup (Badge keeps its own data-component).
      def badge
        Poetry::Ui::Badge::Component.new({ variant:, href: }.merge(root_attributes.except("data-component")))
      end

      def tag_attributes
        element_attributes(:tag, { "class" => classnames(css(:tag), (css(:tag_themed) if themed)) })
      end
    end
  end
end
