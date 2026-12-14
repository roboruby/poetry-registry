# frozen_string_literal: true

module Community
  module KiboUiImageZoom
    # An image that zooms. The block is the image; the controller takes the
    # first img inside once it has loaded. A click on it, or Enter on the
    # zoom button that shows at its top right when it takes focus, opens a
    # modal dialog where a copy of the image flies from its place to the
    # middle of the window, as large as the window allows (less
    # zoom_margin: on every side) and never past the picture's own size,
    # over a blurred backdrop. A click anywhere, Escape, the round button at
    # the top right, a turn of the mouse wheel or a vertical swipe flies it
    # back. The page does not scroll while it is zoomed, and focus returns
    # to where it was.
    #
    # A person's zoom and unzoom keep the zoomed value current and dispatch
    # community--kibo-ui-image-zoom:change with { zoomed }; a script that
    # writes the value zooms or unzooms with no event.
    #
    # Adapted from Kibo UI's image-zoom (MIT, Copyright (c) 2023 — Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The React version
    # wraps a zoom library; this one is its own controller over a native
    # dialog.
    #
    # @example A photo that zooms
    #   <%= kibo_ui_image_zoom do %>
    #     <%= image_tag "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1200&h=800&fit=crop",
    #                   alt: "A ridge above the clouds", width: 1200, height: 800, class: "h-auto w-96" %>
    #   <% end %>
    # @example A dark backdrop, a margin and a larger file for the zoomed view
    #   <%= kibo_ui_image_zoom(backdrop_class: "bg-black/80", zoom_margin: 48, zoom_src: @photo.url(:large)) do %>
    #     <%= image_tag @photo.url(:thumb), alt: @photo.caption, class: "h-auto w-64" %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_image_zoom

      AGENT_RULES = [
        "The block is the image: an img (image_tag) with its alt; the controller zooms the first img inside.",
        "The zoomed image is never larger than the picture's own size; pass zoom_src: for a larger file, " \
        "which then fills the window less zoom_margin:.",
        "Listen for community--kibo-ui-image-zoom:change (detail { zoomed }) to act on a person's zoom; " \
        "zoomed: true opens it zoomed when the controller connects.",
        "backdrop_class: replaces the backdrop's colour or blur, such as bg-black/80."
      ].freeze

      requires_content "the image: an img with its alt, such as image_tag(url, alt: ...)"

      use_stimulus do
        on :root do
          controller :"community--kibo-ui-image-zoom" do
            register
            value :zoomed, if: :zoomed
            value :zoom_margin, if: -> { zoom_margin.positive? }
            value :zoom_src, if: -> { zoom_src.present? }
            value :zoom_label
          end
        end
        on :content do
          controller :"community--kibo-ui-image-zoom" do
            target :content
            action :zoom_image, on: :click
          end
        end
        on :ghost do
          controller(:"community--kibo-ui-image-zoom") { target :ghost }
        end
        on :button do
          controller :"community--kibo-ui-image-zoom" do
            target :button
            action :zoom, on: :click
          end
        end
        on :dialog do
          controller :"community--kibo-ui-image-zoom" do
            target :dialog
            action :dismiss, on: :click
            action :cancel, on: :cancel
            action :closed, on: :close
          end
        end
        on :overlay do
          controller(:"community--kibo-ui-image-zoom") { target :overlay }
        end
        on :image do
          controller :"community--kibo-ui-image-zoom" do
            target :image
            action :settled, on: :transitionend
          end
        end
      end

      option :zoomed, :boolean, default: false, doc: "Opens zoomed: the controller zooms the image as it connects, with no flight."
      option :zoom_margin, :integer, default: 0, doc: "The pixels kept clear round the zoomed image at the window's edges."
      option :zoom_src, :string, doc: "A larger file shown once zoomed; the zoomed image then fills the window, less the margin."
      option :backdrop_class, :string, doc: "Classes for the backdrop behind the zoomed image, such as bg-black/80; " \
                                            "they replace the default colour or blur where they conflict."

      validates :zoom_margin, numericality: { greater_than_or_equal_to: 0 }

      part "kibo-ui-image-zoom", "The root round the image, the zoom button and the dialog",
           states: { "data-found" => "set by the controller once the image has loaded and can zoom",
                     "data-zoomed" => "set from the start of a zoom until the image is back in its place" }
      part "kibo-ui-image-zoom-content", "Holds the host's image; invisible while it is zoomed"
      part "kibo-ui-image-zoom-ghost", "Laid over the image by the controller; holds the zoom button"
      part "kibo-ui-image-zoom-button", "The zoom button, out of sight until it has focus"
      part "kibo-ui-image-zoom-dialog", "The modal dialog the zoomed image shows in"
      part "kibo-ui-image-zoom-overlay", "The backdrop behind the zoomed image",
           states: { "data-state" => { condition: "visible while zooming or zoomed, hidden on the way back",
                                       values: %w[visible hidden] } }
      part "kibo-ui-image-zoom-stage", "The full-window layer over the backdrop; a click on it zooms out"
      part "kibo-ui-image-zoom-image", "The zoomed copy of the image, placed and scaled by the controller"
      part "kibo-ui-image-zoom-close", "The unzoom button at the window's top right"

      # Raises without the image.
      # @api private
      def before_render
        ensure_content!
      end

      # The zoom button's name before the image's alt is added to it.
      def zoom_label = t("community.kibo_ui_image_zoom.zoom", default: "Expand image")

      private

      def unzoom_label = t("community.kibo_ui_image_zoom.unzoom", default: "Minimize image")

      # The zoomed copy's id: the dialog is named by its alt.
      def image_id = @image_id ||= "#{poetry_instance_id("kibo-ui-image-zoom")}-image"

      def button_attributes = element_attributes(:button, { "type" => "button", "aria-label" => zoom_label })

      def dialog_attributes = element_attributes(:dialog, { "aria-labelledby" => image_id })

      # The backdrop, its classes merged with backdrop_class: so a colour
      # or blur passed in takes the default's place.
      def overlay_attributes
        classes = Poetry::Core::HTML::Attributes.new("class" => css(:overlay)).merge_classes(backdrop_class)["class"]
        element_attributes(:overlay, { "class" => classes, "data-state" => "hidden" })
      end

      def image_attributes = element_attributes(:image, { "id" => image_id, "alt" => "" })

      def close_attributes = element_attributes(:close, { "type" => "button", "aria-label" => unzoom_label })

      def icon(name) = render(Poetry::Ui::Icon::Component.new(name: name, class: css(:icon)))
    end
  end
end
