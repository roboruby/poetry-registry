# frozen_string_literal: true

module Community
  module AstryxComponentLightbox
    # A full-screen viewer for images and videos: a native modal <dialog>
    # over a 2px blur of the page, the current item fitted and centred, a
    # ghost Close button at the top end and, when an item has a caption, a
    # dark band across the bottom that shows two lines of it and a "more"
    # link that opens the rest over the photo. With more than one item it
    # is a gallery: Previous and Next at mid-height (disabled at the ends,
    # they never wrap), the position ("2 / 4") at the top start, and the
    # arrow keys and a finger's swipe moving between items. The chrome is
    # dark in both schemes.
    #
    # zoom: lets an image zoom 2x about the point a double-click lands
    # on, or about the centre from Enter or Space on the photo and from +,
    # and back (- and 0 too); a zoomed photo pans with a drag, a trackpad's
    # scroll or the arrow keys, and a pinch on a trackpad (ctrl and the
    # wheel) zooms about the pointer. A video plays in the browser's own
    # controls and never zooms.
    #
    # The block holds the page's triggers: an element given
    # lightbox.trigger_attributes(index) opens the viewer at that item.
    # Escape, Close and a mouse click beside the media close it and give focus
    # back to the trigger. A host's script drives it through the
    # open and index values on the root, and hears
    # community--astryx-component-lightbox:open-change ({ open }) and
    # :index-change ({ index }).
    #
    # Adapted from Astryx's Lightbox (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Lightbox/Lightbox.tsx and useLightbox.tsx at v0.7.22,
    # the zoom geometry from zoomStage.ts and useZoomCore.ts, and the
    # English from locales/en.json.
    #
    # @example One photo, opened from a button
    #   <%= astryx_component_lightbox(media: { src: photo.url, alt: photo.alt, caption: photo.caption }) do |lightbox| %>
    #     <%= poetry_button(variant: :secondary, **lightbox.trigger_attributes) { "View image" } %>
    #   <% end %>
    #
    # @example A gallery opened from its thumbnails, with zoom
    #   <%= astryx_component_lightbox(media: photos.map { { src: _1.url, alt: _1.alt, caption: _1.caption } }, zoom: true) do |lightbox| %>
    #     <% photos.each_with_index do |photo, index| %>
    #       <%= tag.button(type: "button", "aria-label": "Open #{photo.alt}", **lightbox.trigger_attributes(index)) do %>
    #         <%= image_tag(photo.thumb_url, alt: "") %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_lightbox

      IDENTIFIER = "community--astryx-component-lightbox"
      # The attribute a trigger carries: the index of the item it opens.
      TRIGGER = "data-astryx-component-lightbox-trigger"
      TYPES = %i[image video].freeze

      # The original's English for each string, the default of its lookup.
      ENGLISH = {
        close: "Close", previous: "Previous", next: "Next", zoom: "Zoom",
        zoomed_in: "Zoomed in, use arrow keys to pan", zoomed_out: "Zoomed out",
        caption_more: "more", caption_less: "less", media_viewer: "Media viewer",
        image_position: "Image %{index} of %{total}", media_position: "%{alt}, %{index} of %{total}"
      }.freeze

      AGENT_RULES = [
        "media: is one hash or a list of hashes with src: and alt: (required), caption: and type: (:image, the default, or :video).",
        "Put each trigger in the block and give it **lightbox.trigger_attributes(index); use a <button> (poetry_button or tag.button).",
        "index: is the item it opens at; open: true opens it when the page loads. A script writes the root's open and index values.",
        "Listen for community--astryx-component-lightbox:open-change ({ open }) and :index-change ({ index })."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            value :open
            value :index, from: :current_index
            value :zoom
            value :auto_play
            value :messages
            action :trigger, on: :click
            action :resized, on: :resize, at: :window
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :dialog do
          controller IDENTIFIER do
            target :dialog
            action :cancel, on: :cancel
            action :closed, on: :close
            action :press, on: :pointerdown
            action :dismiss, on: :click
            action :keydown, on: :keydown
          end
        end
        on :viewport do
          controller IDENTIFIER do
            target :viewport
            action :zoom_at, on: :dblclick
            action :drag_start, on: :pointerdown
            action :drag_move, on: :pointermove
            action :drag_end, on: %i[pointerup pointercancel]
          end
        end
        on :page do
          controller(IDENTIFIER) { target :page }
        end
        on :media do
          controller IDENTIFIER do
            action :zoom_key, on: :keydown
          end
        end
        on :close do
          controller IDENTIFIER do
            target :close
            action :close, on: :click
          end
        end
        on :previous do
          controller IDENTIFIER do
            target :previous
            action :previous, on: :click
          end
        end
        on :next do
          controller IDENTIFIER do
            target :next
            action :next, on: :click
          end
        end
        on :counter do
          controller(IDENTIFIER) { target :counter }
        end
        on :toggle do
          controller IDENTIFIER do
            action :toggle_caption, on: :click
          end
        end
        on :status do
          controller(IDENTIFIER) { target :status }
        end
      end

      option :media, ActiveModel::Type::Value.new, required: true,
                                                   doc: "One item or a list: hashes with src: and alt:, and caption: and type: " \
                                                        "(:image or :video)."
      option :index, :integer, default: 0, doc: "The item shown first, from 0; a gallery opens there."
      option :open, :boolean, default: false, doc: "Opens the viewer as the page loads."
      option :zoom, :boolean, default: false,
                            doc: "Lets an image zoom: a double-click, Enter or Space on the photo, + and -, and a trackpad pinch."
      option :auto_play, :boolean, default: false, doc: "Plays a video as it is shown."
      option :close_label, :string, doc: "Close's name (\"Close\")."
      option :previous_label, :string, doc: "Previous's name (\"Previous\")."
      option :next_label, :string, doc: "Next's name (\"Next\")."
      option :zoom_label, :string, doc: "The photo's name as the zoom button (\"Zoom\")."
      option :zoomed_in_label, :string, doc: "What a screen reader hears on zooming in (\"Zoomed in, use arrow keys to pan\")."
      option :zoomed_out_label, :string, doc: "What a screen reader hears on zooming out (\"Zoomed out\")."
      option :caption_more_label, :string, doc: "The link that opens a long caption (\"more\")."
      option :caption_less_label, :string, doc: "The link that closes it (\"less\")."
      option :media_viewer_label, :string, doc: "The viewer's name for an item with no alt (\"Media viewer\")."
      option :image_position_label, :string,
             doc: "Heard on moving to an item with no alt, with %{index} and %{total} (\"Image %{index} of %{total}\")."
      option :media_position_label, :string,
             doc: "Heard on moving to an item, with %{alt}, %{index} and %{total} (\"%{alt}, %{index} of %{total}\")."

      part "astryx-component-lightbox", "The wrapper, display: contents, round the triggers and the viewer; the controller rides here",
           states: { "data-zoomed" => "the photo is zoomed (the controller sets it)" }
      part "astryx-component-lightbox-dialog", "The native modal <dialog>, the whole viewport, named by the current item's alt"
      part "astryx-component-lightbox-viewer", "The dark surface inside the dialog that lays out the stage and the controls"
      part "astryx-component-lightbox-chrome", "A layer of controls over the stage that lets clicks through"
      part "astryx-component-lightbox-close", "The wrapper that places the Close button",
           states: { "data-backing" => "with zoom: the round dark backing the button sits on" }
      part "astryx-component-lightbox-previous", "The wrapper that places Previous, in a gallery; its button is aria-disabled on the first item",
           states: { "data-backing" => "with zoom: the round dark backing the button sits on" }
      part "astryx-component-lightbox-next", "The wrapper that places Next, in a gallery; its button is aria-disabled on the last item",
           states: { "data-backing" => "with zoom: the round dark backing the button sits on" }
      part "astryx-component-lightbox-counter", "The position in a gallery (\"2 / 4\")",
           states: { "data-backing" => "with zoom: the round dark backing behind the words" }
      part "astryx-component-lightbox-stage", "The area the items show in"
      part "astryx-component-lightbox-viewport", "The clipped box that takes the double-click, the drag and the swipe",
           states: {
             "data-over-photo" => "a mouse or a pen hovers over the photo (the controller sets it)",
             "data-dragging" => "a drag pans the zoomed photo (the controller sets it)"
           }
      part "astryx-component-lightbox-track", "The two rows every page shares: the photo's and the caption band's"
      part "astryx-component-lightbox-page", "One item and its caption; only the current one shows",
           states: { "data-current" => "the item shown" }
      part "astryx-component-lightbox-media", "The box the item is fitted and centred in; with zoom, the image's zoom button"
      part "astryx-component-lightbox-image", "An image item"
      part "astryx-component-lightbox-video", "A video item, with the browser's controls"
      part "astryx-component-lightbox-band", "The dark caption band, two lines tall, under every page's item",
           states: { "data-bare" => "this item has no caption, so the band shows no backing" }
      part "astryx-component-lightbox-caption", "The caption, clamped in the band or open over the photo",
           states: {
             "data-open" => "the whole caption is open over the photo (the controller sets it)",
             "data-clamped" => "two lines cut the caption short, so the toggle shows (the controller sets it)",
             "data-scrolling" => "the open caption scrolls (the controller sets it)"
           }
      part "astryx-component-lightbox-caption-text", "The caption's words: the dialog's description"
      part "astryx-component-lightbox-place", "The toggle's room at the end of the caption's last line, hidden from assistive technology"
      part "astryx-component-lightbox-toggle", "The more and less link"
      part "astryx-component-lightbox-status", "The polite live region inside the dialog"

      Item = Data.define(:src, :alt, :caption, :type)

      # Checks the media and the index.
      # @api private
      def before_render
        raise ArgumentError, "AstryxComponentLightbox needs at least one item in media:" if items.empty?

        items.each do |item|
          raise ArgumentError, "AstryxComponentLightbox media needs a src: on every item" if item.src.blank?
          raise ArgumentError, "AstryxComponentLightbox media type: is :image or :video, not #{item.type.inspect}" unless TYPES.include?(item.type)
        end
      end

      # The attributes that make an element a trigger: a click on it opens
      # the viewer at +index+. Give them to a <button>.
      def trigger_attributes(index = 0)
        { TRIGGER.to_sym => index.to_i.to_s, "aria-haspopup": "dialog" }
      end

      # The items, read from media:.
      # @api private
      def items
        @items ||= (media.is_a?(Hash) ? [ media ] : Array(media)).map do |raw|
          item = raw.to_h.symbolize_keys
          Item.new(src: item[:src].to_s, alt: item[:alt].to_s, caption: item[:caption].presence,
                   type: (item[:type] || :image).to_sym)
        end
      end

      # The item shown first, kept inside the list.
      # @api private
      def current_index = @current_index ||= index.to_i.clamp(0, items.size - 1)

      # The strings the controller writes after load.
      # @api private
      def messages
        %i[zoomed_in zoomed_out caption_more caption_less media_viewer image_position media_position].to_h do |key|
          [ key.to_s.camelize(:lower), say(key) ]
        end
      end

      private

      def gallery? = items.size > 1
      def band? = items.any? { _1.caption.present? }
      def zoomable?(item) = zoom && item.type == :image
      def current = items[current_index]

      def base_id = @base_id ||= poetry_instance_id("astryx-component-lightbox")
      def caption_text_id(index) = "#{base_id}-caption-#{index}"
      def caption_id(index) = "#{base_id}-full-caption-#{index}"

      # The dialog, named by the current item's alt and described by its caption.
      def dialog_attributes
        element_attributes(:dialog, {
                             "aria-label" => current.alt.presence || say(:media_viewer),
                             "aria-describedby" => (caption_text_id(current_index) if current.caption.present?)
                           }.compact)
      end

      def page_attributes(index)
        attrs = { "data-index" => index.to_s, "data-alt" => items[index].alt, "data-type" => items[index].type.to_s }
        if index == current_index
          attrs["data-current"] = ""
        else
          attrs["hidden"] = true
        end
        element_attributes(:page, attrs)
      end

      # With zoom, an image's box is its zoom button.
      def media_attributes(item)
        attrs = zoomable?(item) ? { "role" => "button", "tabindex" => "0", "aria-pressed" => "false", "aria-label" => say(:zoom) } : {}
        element_attributes(:media, attrs, stimulus: (zoomable?(item) ? :media : false))
      end

      def media_tag(item)
        if item.type == :video
          element_tag(:video, "", **element_attributes(:video, { "src" => item.src, "aria-label" => item.alt, "controls" => true,
                                                                 "preload" => "metadata", "playsinline" => true }))
        else
          element_tag(:img, **element_attributes(:image, { "src" => item.src, "alt" => item.alt, "draggable" => "false",
                                                           "decoding" => "async" }))
        end
      end

      def band_attributes(item)
        element_attributes(:band, item.caption.present? ? {} : { "data-bare" => "" })
      end

      # A control: a ghost icon Button in a wrapper that places it and, with
      # zoom, is the round dark backing it sits on. An end control is
      # aria-disabled, so it keeps its focus, as the original's does.
      def control(part, icon:, label:, disabled: false)
        extra = disabled ? { "aria-disabled": "true" } : {}
        button = Poetry::Ui::Button::Component.new(variant: :ghost, size: :icon, label: label, **extra)
        inner = render(button) { |b| b.with_leading { render(Poetry::Ui::Icon::Component.new(name: icon, class: "size-4")) } }
        element_tag(:span, inner, **element_attributes(part, zoom ? { "data-backing" => "" } : {}))
      end

      def close_control = control(:close, icon: :x, label: say(:close))
      def previous_control = control(:previous, icon: :"chevron-left", label: say(:previous), disabled: current_index.zero?)
      def next_control = control(:next, icon: :"chevron-right", label: say(:next), disabled: current_index == items.size - 1)

      def counter_attributes = element_attributes(:counter, zoom ? { "data-backing" => "" } : {})

      def counter_text = "#{current_index + 1} / #{items.size}"

      def say(key)
        given = public_send(:"#{key}_label")
        given.presence || t("community.astryx_component_lightbox.#{key}", default: ENGLISH.fetch(key))
      end
    end
  end
end
