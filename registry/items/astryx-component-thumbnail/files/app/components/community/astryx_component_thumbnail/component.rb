# frozen_string_literal: true

module Community
  module AstryxComponentThumbnail
    # A square 64px preview of an image attachment. It shows the picture,
    # cut to the square with a 1px inset edge; a pulsing skeleton while it
    # uploads with no picture yet; the picture under a spinner on a dark scrim
    # while it uploads with one; and an image silhouette when there is no
    # picture or the picture fails to load. It is a group named by its label
    # and alt text, and label: shows in a tooltip above it.
    #
    # button: true makes the picture a button that dispatches
    # community--astryx-component-thumbnail:open, and href: makes it a link;
    # either shows a hover and press tint. removable: true adds a 20px close
    # button in the top end corner, on a dark scrim, that dispatches a
    # cancelable community--astryx-component-thumbnail:remove and, unless a
    # listener cancels it, takes the thumbnail away. The close button shows
    # on hover and keyboard focus (always on a touch screen), or always.
    # Disabled, the thumbnail is dimmed and takes no pointer; its buttons stay
    # tab stops and do nothing.
    #
    # Adapted from Astryx's Thumbnail (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Thumbnail/Thumbnail.tsx at v0.7.22. The original's
    # onClick is the open event (or a link), and its onRemove the remove event.
    #
    # @example A picture with its file name, one that opens, and one that uploads
    #   <%= astryx_component_thumbnail(src: photo_url, alt: "Snowy mountain peaks", label: "snowy-peaks.jpg") %>
    #   <%= astryx_component_thumbnail(src: photo_url, alt: "Misty valley", label: "misty-valley.jpg",
    #         button: true, removable: true, show_remove_on: :always) %>
    #   <%= astryx_component_thumbnail(src: preview_url, alt: "Misty valley", label: "misty-valley.jpg", loading: true) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_thumbnail

      SHOW_REMOVE_ON = %i[hover always].freeze
      # Addresses a link must never follow, as the original's link rule has it.
      BLOCKED_DESTINATION = %r{\A(?:javascript:|vbscript:|data:text/html)}i
      # The original's image silhouette, drawn in the icon's colour.
      PLACEHOLDER = "M21 19V5a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2M8.5 " \
                    "13.5l2.5 3 3.5-4.5 4.5 6H5l3.5-5.5z"
      # Host handlers on the picture's button that an Open that cannot act
      # must not run.
      WITHHELD = %w[data-action data-command command commandfor onclick].freeze
      # The tooltip opens on focus inside the thumbnail, so its focus and
      # blur actions listen for the events that bubble.
      FOCUS_ACTIONS = { "focus->" => "focusin->", "blur->" => "focusout->" }.freeze
      private_constant :FOCUS_ACTIONS

      AGENT_RULES = [
        "Pass label: with the file name and alt: describing the picture: together they name the thumbnail, and label: is its tooltip.",
        "loading: true without src: is the skeleton; with src: it is the picture under a spinner, for an upload in flight.",
        "button: true dispatches community--astryx-component-thumbnail:open; listen on the thumbnail, or pass a lightbox's " \
        "trigger_attributes(index) as open_attributes:. href: makes it a link to a detail page instead.",
        "removable: true dispatches a cancelable community--astryx-component-thumbnail:remove and takes the thumbnail away " \
        "unless a listener calls preventDefault().",
        "src: is a URL the browser loads; the component never bundles an image."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-thumbnail", if: :wired? do
            register
            value :label, if: -> { label.present? }
          end
        end
        on :open do
          controller :"community--astryx-component-thumbnail" do
            action :open, on: :click
            action :hold_key, on: :keydown
          end
        end
        on :remove_button do
          controller :"community--astryx-component-thumbnail" do
            action :remove, on: :click
            action :hold_key, on: :keydown
          end
        end
      end

      option :src, :string, doc: "The picture's address. Without it the silhouette shows (or the skeleton while loading)."
      option :alt, :string, doc: "What the picture shows. Without it the picture is decorative and hidden from assistive tech."
      option :label, :string, doc: "The file name: part of the thumbnail's name, and shown in a tooltip above it."
      option :loading, :boolean, default: false,
                                 doc: "Uploading: the skeleton without src:, the picture under a spinner with it."
      option :disabled, :boolean, default: false,
                                  doc: "Half opacity and no pointer; its buttons stay tab stops and do nothing."
      option :removable, :boolean, default: false,
                                   doc: "Adds the close button that dispatches the remove event and takes the thumbnail away."
      option :show_remove_on, :symbol, default: :hover,
                                       doc: "hover (on hover and keyboard focus, always on a touch screen) or always."
      option :button, :boolean, default: false, doc: "Makes the picture a button that dispatches the open event."
      option :href, :string, doc: "Makes the picture a link; a javascript:, vbscript: or data:text/html address links nowhere."
      option :open_attributes, ActiveModel::Type::Value.new, default: {},
                                                             doc: "Attributes for the picture's button or link (a lightbox's " \
                                                                  "trigger_attributes); they make it a button."

      validates :show_remove_on, inclusion: { in: SHOW_REMOVE_ON }

      part "astryx-component-thumbnail", "The group, named by the label and alt text. With a label it is the tooltip's " \
                                         "trigger (slot tooltip-trigger), found by its class",
           states: {
             "data-disabled" => "set when disabled",
             "data-loading" => "set while loading",
             "data-interactive" => "set when the picture opens and can: it shows the hover and press tint",
             "data-remove-on" => { condition: "with removable: true", values: SHOW_REMOVE_ON.map(&:to_s) }
           }
      part "astryx-component-thumbnail-box", "The rounded square: it clips the picture and draws the focus ring"
      part "astryx-component-thumbnail-open", "The button or link over the picture; aria-disabled while it cannot act"
      part "astryx-component-thumbnail-image", "The picture, cut to the square; hidden when it fails to load"
      part "astryx-component-thumbnail-placeholder", "The silhouette; with data-fallback it shows only when the picture failed"
      part "astryx-component-thumbnail-border", "The 1px inset edge over the picture"
      part "astryx-component-thumbnail-overlay", "The scrim and spinner over the picture while it uploads"
      part "astryx-component-thumbnail-remove", "The top end corner holding the close button"
      part "astryx-component-thumbnail-announcement", "The polite region that announces an upload starting"

      # The thumbnail, inside a tooltip when it has a label and is enabled.
      # @api private
      def call
        return group(nil) if label.blank? || disabled

        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200, class: css(:tooltip),
                                                  content_class: css(:bubble))) do |tip|
          tip.with_trigger(compose: true) { |wiring| group(wiring) }
          label
        end
      end

      # The group's role and name, and its state as data attributes the
      # stylesheet reads. A host's attributes land here.
      # @api private
      def root_attributes(attrs = {})
        own = { "role" => "group", "aria-label" => accessible_name }
        own["data-disabled"] = "" if disabled
        own["data-loading"] = "" if loading
        own["data-interactive"] = "" if interactive?
        own["data-remove-on"] = show_remove_on.to_s if removable
        super(own.merge(attrs))
      end

      private

      def group(wiring)
        attrs = root_attributes
        attrs = Poetry::Core::HTML::Attributes.merged(attrs.except("data-slot"), focus_within(wiring)) if wiring
        element_tag(:div, safe_join([ box, announcement ].compact), **attrs.symbolize_keys)
      end

      # The tooltip's trigger wiring, its focus and blur as focusin and focusout.
      def focus_within(wiring)
        wiring = wiring.deep_dup
        data = wiring[:data]
        data[:action] = data[:action].to_s.gsub(Regexp.union(FOCUS_ACTIONS.keys), FOCUS_ACTIONS) if data
        wiring
      end

      def picture? = src.present?
      def link? = href.present?
      def open? = button || link? || extra_open_attributes.any?
      def interactive? = open? && !disabled && !loading && (!link? || safe_href?)
      def wired? = picture? || open? || removable || loading

      # The host's attributes for the picture's button, flat (data-x, aria-x).
      def extra_open_attributes = @extra_open_attributes ||= Poetry::Core::HTML::Attributes.merged((open_attributes || {}).to_h)

      # The name the group, its Open and its close button share: the label
      # and the alt text, either alone, or the generic word.
      def accessible_name
        @accessible_name ||=
          if label.present? && alt.present?
            say(:name_with_alt, "%{label} — %{alt}", label:, alt:)
          else
            label.presence || alt.presence || say(:fallback_name, "Thumbnail")
          end
      end

      def say(key, default, **values) = t("community.astryx_component_thumbnail.#{key}", default:, **values)

      def safe_href?
        address = href.to_s.gsub(/[\x00-\x1f\x7f]/, "").strip.sub(/\A([a-z][a-z\d+.-]*:) +/i, '\1')
        !address.match?(BLOCKED_DESTINATION)
      end

      def box
        parts = [ open? ? open_control : picture, border, overlay, remove_slot ].compact
        element_tag(:div, safe_join(parts), **element_attributes(:box))
      end

      # What the square shows: the picture with its fallback silhouette, the
      # skeleton while uploading with no picture, or the silhouette.
      def picture
        return safe_join([ image, placeholder(fallback: true) ]) if picture?
        return skeleton if loading

        placeholder
      end

      def image
        attrs = { "src" => src, "alt" => alt.to_s }
        attrs.merge!("role" => "presentation", "aria-hidden" => "true") if alt.blank?
        element_tag(:img, **element_attributes(:image, attrs))
      end

      def placeholder(fallback: false)
        svg = element_tag(:svg, element_tag(:path, "", "d" => PLACEHOLDER),
                          "width" => 24, "height" => 24, "viewBox" => "0 0 24 24", "fill" => "currentColor",
                          "aria-hidden" => "true")
        element_tag(:div, svg, **element_attributes(:placeholder, fallback ? { "data-fallback" => "" } : {}))
      end

      def skeleton
        render Poetry::Ui::Skeleton::Component.new(class: css(:skeleton), "aria-hidden": "true")
      end

      # The button or link over the picture. While it cannot act it keeps
      # its tab stop, says it is disabled, and the controller holds back its
      # click, Enter and Space.
      def open_control
        own = { "aria-label" => say(:open, "Open %{name}", name: accessible_name) }
        own["aria-disabled"] = "true" unless interactive?
        tag_name = link? ? :a : :button
        if link?
          own["href"] = href if interactive?
          own.merge!("role" => "link", "tabindex" => "0") unless interactive?
        else
          own["type"] = "button"
        end
        host = interactive? ? extra_open_attributes : extra_open_attributes.except(*WITHHELD)
        attrs = Poetry::Core::HTML::Attributes.merged(element_attributes(:open, own), host)
        element_tag(tag_name, picture, **attrs.symbolize_keys)
      end

      def border
        element_tag(:div, "", **element_attributes(:border)) if picture?
      end

      # The upload scrim, its spinner hidden from assistive tech: the
      # announcement region says it instead.
      def overlay
        return unless loading && picture?

        spinner = render(Community::AstryxComponentSpinner::Component.new(size: :sm, shade: :on_media))
        element_tag(:div, spinner, **element_attributes(:overlay, { "aria-hidden" => "true" }))
      end

      def remove_slot
        return unless removable

        element_tag(:div, remove_button, **element_attributes(:remove))
      end

      def remove_button
        own = { "data-astryx-component-thumbnail-remove" => "", "class" => css(:remove_button) }
        own["aria-disabled"] = "true" if disabled
        attrs = Poetry::Core::HTML::Attributes.merged(own, stimulus_attributes_for(:remove_button))
        icon = render(Poetry::Ui::Icon::Component.new(name: :x, class: css(:remove_icon)))
        render(Poetry::Ui::Button::Component.new(variant: :secondary, size: :"icon-sm",
                                                 label: say(:remove, "Remove %{name}", name: accessible_name),
                                                 **attrs.symbolize_keys)) { icon }
      end

      # The region that says "Loading" once an upload starts.
      def announcement
        return unless picture?

        element_tag(:span, "", **element_attributes(:announcement, {
                                                      "role" => "status",
                                                      "data-loading-text" => say(:loading, "Loading")
                                                    }))
      end
    end
  end
end
