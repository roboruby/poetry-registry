# frozen_string_literal: true

module Community
  module ToolUiImageGallery
    # A gallery of images an assistant found, in a bordered card: an
    # optional title and description, then a grid of square thumbnails
    # (portrait images span two rows; two columns, three from a medium
    # card, four from a large one). A thumbnail opens a full-screen
    # lightbox with the image, its title, caption and source link; Escape,
    # the close button or a click outside the image closes it. Where the
    # browser has view transitions the thumbnail grows into place. A
    # thumbnail that fails to load shows its alt text instead.
    #
    # Adapted from tool-ui's image-gallery (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example The images a search tool returned
    #   <%= tool_ui_image_gallery(id: "search-1", title: "Lighthouses", description: "Six results",
    #         images: results.map { { id: _1.id, src: _1.url, alt: _1.alt, width: _1.width, height: _1.height,
    #                                 title: _1.title, caption: _1.caption, source: { label: "Unsplash", url: _1.page } } }) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_image_gallery

      AGENT_RULES = [
        "images: is a list of hashes with id, src, alt, width and height (required), and title, caption and source { label, url } (optional).",
        "width and height decide the layout: a portrait image (narrower than 0.9 of its height) spans two rows.",
        "A source url must be http or https, or relative; anything else shows the label without a link."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-image-gallery" do
            register
          end
        end
        on :thumb do
          controller :"community--tool-ui-image-gallery" do
            target :thumb
            action :open, on: :click
          end
        end
        on :image do
          controller :"community--tool-ui-image-gallery" do
            target :image
            action :failed, on: :error
          end
        end
        on :fallback do
          controller :"community--tool-ui-image-gallery" do
            target :fallback
          end
        end
        on :dialog do
          controller :"community--tool-ui-image-gallery" do
            target :dialog
            action :dismiss, on: :click
            action :cancel, on: :cancel
            action :closed, on: :close
          end
        end
        on :close do
          controller :"community--tool-ui-image-gallery" do
            action :close, on: :click
          end
        end
        on :slide do
          controller :"community--tool-ui-image-gallery" do
            target :slide
          end
        end
        on :slide_image do
          controller :"community--tool-ui-image-gallery" do
            target :slide_image
          end
        end
      end

      option :images, ActiveModel::Type::Value.new, required: true,
        doc: "The images: hashes with id, src, alt, width, height, and optional title, caption and source { label, url }."
      option :id, :string, doc: "The tool call's id, written to data-tool-ui-id."
      option :title, :string, doc: "The heading above the grid."
      option :description, :string, doc: "A line below the heading."

      part "tool-ui-image-gallery", "The article root"
      part "tool-ui-image-gallery-header", "The title and description"
      part "tool-ui-image-gallery-grid", "The grid of thumbnails"
      part "tool-ui-image-gallery-item", "One thumbnail"
      part "tool-ui-image-gallery-lightbox", "The full-screen dialog"
      part "tool-ui-image-gallery-slide", "One image with its title, caption and source in the lightbox"
      part "tool-ui-image-gallery-caption", "A slide's title, caption and source; a click on it keeps the lightbox open"

      Image = Data.define(:id, :src, :alt, :width, :height, :title, :caption, :source_label, :source_url)

      private

      def root_attributes = super({ "data-tool-ui-id" => id }.compact)

      def items
        @items ||= Array(images).map do |raw|
          image = raw.to_h.symbolize_keys
          source = image[:source].to_h.symbolize_keys
          Image.new(id: image[:id].to_s, src: image[:src], alt: image[:alt], width: image[:width].to_f, height: image[:height].to_f,
                    title: image[:title], caption: image[:caption], source_label: source[:label], source_url: safe_href(source[:url]))
        end
      end

      def header? = title.present? || description.present?

      # A portrait image that is not nearly square spans two rows.
      def portrait?(image)
        return false unless image.width.positive? && image.height.positive?

        ratio = image.width / image.height
        ratio < 0.9
      end

      # http(s) and relative URLs only.
      def safe_href(href)
        candidate = href.to_s.strip
        return if candidate.empty? || candidate.match?(/[\u0000-\u001F\u007F]/)
        return candidate if candidate.start_with?("/", "./", "../", "?", "#") && !candidate.start_with?("//")

        uri = URI.parse(candidate)
        candidate if uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        nil
      end
    end
  end
end
