# frozen_string_literal: true

module Community
  module AssistantUiElementsImageGallery
    # A grid of image thumbnails (two columns, three once the gallery is
    # wide enough) that opens a lightbox: the image at full size with its
    # caption and source, a counter and previous / next buttons. Past
    # max_visible: the last tile carries "+n", and every image, the hidden
    # ones too, is reachable in the lightbox. The lightbox is one
    # poetry_dialog for the whole gallery: the grid is its composed trigger,
    # so each thumbnail carries the dialog's open action, and the Stimulus
    # controller (community--assistant-ui-elements-image-gallery) first
    # shows that thumbnail's slide. Every slide is rendered by the server
    # (only the first shown), so each image loads eagerly and the arrows,
    # buttons and a failed-image fallback are browser work only.
    #
    # Adapted from @assistant-ui/elements-image-gallery (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_image_gallery(images: [
    #         { id: "1", src: "/a.jpg", alt: "A lake", caption: "Morning", source: { label: "Unsplash", url: "https://unsplash.com" } }
    #       ], max_visible: 6) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_image_gallery

      CONTROLLER = "community--assistant-ui-elements-image-gallery"
      RANGE = Community::AssistantUiElementsRangeHelper
      HREF = Community::AssistantUiElementsHrefHelper

      AGENT_RULES = [
        "images: is a list of {id:, src:, alt:, caption:, source: {label:, url:}} hashes; caption and source are optional.",
        "max_visible: (default 6) caps the thumbnails; the last one shows +n and the lightbox reaches every image.",
        "Opening an image dispatches community--assistant-ui-elements-image-gallery:open with detail { id }."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-image-gallery" do
            register
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :images, ActiveModel::Type::Value.new, default: [],
             doc: "The images: {id:, src:, alt:, caption:, source: {label:, url:}} hashes."
      option :max_visible, ActiveModel::Type::Value.new, default: 6, doc: "How many thumbnails the grid shows (at least 1)."

      part "assistant-ui-elements-image-gallery", "The gallery"
      part "assistant-ui-elements-image-gallery-grid", "The thumbnail grid (the dialog's composed trigger)"
      part "assistant-ui-elements-image-gallery-thumb", "One thumbnail button",
           states: { "data-index" => "its image's index", "data-failed" => "set when the image failed to load" }
      part "assistant-ui-elements-image-gallery-overflow", "The +n veil on the last thumbnail"
      part "assistant-ui-elements-image-gallery-stage", "The lightbox's image area"
      part "assistant-ui-elements-image-gallery-slide", "One image in the lightbox (only the current one is shown)"
      part "assistant-ui-elements-image-gallery-caption", "The current image's caption"
      part "assistant-ui-elements-image-gallery-source", "The current image's source, a link or plain text"
      part "assistant-ui-elements-image-gallery-counter", "The n / total counter"
      part "assistant-ui-elements-image-gallery-previous", "The previous image button"
      part "assistant-ui-elements-image-gallery-next", "The next image button"

      def render? = items.any?

      private

      def items
        @items ||= Array(images).map do |raw|
          image = raw.to_h.with_indifferent_access
          source = (image[:source] || {}).to_h.with_indifferent_access
          { id: image[:id].to_s, src: image[:src].to_s, alt: image[:alt].to_s, caption: image[:caption].presence,
            source_label: source[:label].presence, source_href: HREF.safe_href(source[:url]) }
        end
      end

      def total = items.length

      def visible_count = RANGE.clamp(max_visible.is_a?(String) ? max_visible.to_f : max_visible, 1, total).floor

      def rest = total - visible_count

      def target(name) = { "#{CONTROLLER}-target": name }

      def icon(name, element)
        render(Poetry::Ui::Icon::Component.new(name: name, class: css(element), "aria-hidden": "true"))
      end

      # One thumbnail: the dialog's open wiring plus our own pick, which runs
      # first so the right slide is up before the dialog takes focus.
      def thumb(image, index, wiring)
        own = { type: "button", class: css(:thumb), "aria-label": "Open image: #{image[:alt]}",
                data: { slot: "assistant-ui-elements-image-gallery-thumb", index: index, id: image[:id],
                        action: "click->#{CONTROLLER}#pick", **target("thumb") } }
        content_tag(:button, Poetry::Core::HTML::Attributes.merged(own, wiring)) do
          safe_join([
            tag.img(src: image[:src], alt: image[:alt], loading: "lazy", class: css(:thumb_image),
                    data: { index: index, action: "error->#{CONTROLLER}#failed" }),
            content_tag(:span, icon(:"image-off", :thumb_failed_icon), class: css(:thumb_failed)),
            (overflow_veil if index == visible_count - 1 && rest.positive?)
          ].compact)
        end
      end

      def overflow_veil
        content_tag(:span, "+#{rest}", class: css(:overflow), data: { slot: "assistant-ui-elements-image-gallery-overflow" })
      end

      def slide(image, index)
        content_tag(:div, class: css(:slide), hidden: !index.zero?,
                          data: { slot: "assistant-ui-elements-image-gallery-slide", index: index, **target("slide") }) do
          safe_join([
            tag.img(src: image[:src], alt: image[:alt], loading: "eager", class: css(:slide_image),
                    data: { index: index, action: "error->#{CONTROLLER}#failed" }),
            content_tag(:div, icon(:"image-off", :slide_failed_icon), class: css(:slide_failed))
          ])
        end
      end

      def info(image, index)
        content_tag(:div, class: css(:info_item), hidden: !index.zero?, data: { index: index, **target("info") }) do
          safe_join([
            (content_tag(:p, image[:caption], class: css(:caption), data: { slot: "assistant-ui-elements-image-gallery-caption" }) if image[:caption]),
            source(image)
          ].compact)
        end
      end

      def source(image)
        return unless image[:source_label]

        slot = { slot: "assistant-ui-elements-image-gallery-source" }
        return content_tag(:span, image[:source_label], class: css(:source_text), data: slot) unless image[:source_href]

        link_to(image[:source_href], target: "_blank", rel: "noopener noreferrer", class: css(:source_link), data: slot) do
          safe_join([ content_tag(:span, image[:source_label], class: css(:source_label)),
                      icon(:"external-link", :source_icon),
                      content_tag(:span, "(opens in a new tab)", class: "sr-only") ])
        end
      end

      def step_button(direction)
        first = direction == :previous
        button_tag(type: "button", class: css(:step), disabled: first || total == 1,
                   "aria-label": first ? "Previous image" : "Next image",
                   data: { slot: "assistant-ui-elements-image-gallery-#{direction}", action: "#{CONTROLLER}##{direction}",
                           **target(direction.to_s) }) do
          icon(first ? :"chevron-left" : :"chevron-right", :step_icon)
        end
      end
    end
  end
end
