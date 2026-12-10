# frozen_string_literal: true

module Community
  module AstryxComponentAvatar
    # A person's avatar: a photo, the initials of their name when there is
    # no photo, or a person silhouette when there is no name either. It
    # comes in five named sizes (xsm 20, sm 24, md 36, lg 48, xl 128px) and
    # the original's list of pixel sizes, in three shapes (a circle, a
    # square rounded at the element radius, a plain square), and shows the
    # name in a tooltip on hover and on keyboard focus.
    #
    # Poetry's avatar draws the picture: its initials always render, and
    # the photo layers over them; fallback_src: is a second photo between
    # the two. A photo that fails to load is hidden by the item's
    # controller, so the layer under it shows. The status dot sits in the
    # corner (at four o'clock on a circle),
    # pairs its colour with a shape (a filled dot, a ring, a bar) and joins
    # its label to the accessible name ("Jane Doe, Online"). With href: the
    # avatar is a link, with button: true a <button type="button">; either
    # carries data-astryx-component-avatar-item.
    #
    # Adapted from Astryx's Avatar (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Avatar/
    # Avatar.tsx, AvatarStatusDot.tsx and avatarRing.stylex.ts at v0.7.22,
    # with utils/characters.ts for the initials. The original's onClick is
    # the button's own click here, and its router link component (as:) is
    # not ported.
    #
    # @example A photo with its name in a tooltip, and initials with a status
    #   <%= astryx_component_avatar(name: "Ana Thomas", src: user.avatar_url, size: :xl) %>
    #   <%= astryx_component_avatar(name: "Ben Okafor", size: :lg, status: :neutral, status_label: "Away") %>
    # @example A link, and a button wired to an action
    #   <%= astryx_component_avatar(name: "Itai Jordaan", src: url, href: person_path(itai)) %>
    #   <%= astryx_component_avatar(name: "Margot Schroder", button: true,
    #                               data: { action: "click->profile#open" }) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_avatar

      # The named sizes and the pixels they stand for.
      NAMED_SIZES = { xsm: 20, sm: 24, md: 36, lg: 48, xl: 128 }.freeze
      # The pixel sizes the original takes besides the named ones.
      PIXEL_SIZES = [ 16, 20, 24, 28, 32, 36, 40, 48, 60, 64, 72, 96, 128, 144, 180 ].freeze
      SIZES = (NAMED_SIZES.keys + PIXEL_SIZES).freeze
      SHAPES = %i[circle rounded square].freeze
      # Each status pairs a colour with a shape: a filled dot, a ring, a bar.
      STATUSES = %i[success neutral error].freeze
      GLYPHS = { neutral: :ring, error: :minus }.freeze
      # The dot's tier by the avatar's size, and the field its glyph is
      # drawn in (the dot less its border) with the glyph's stroke.
      TIERS = { small: [ 8, 1 ], medium: [ 16, 1.5 ], large: [ 24, 2 ] }.freeze
      # A character that can stand for a word in initials: a letter, a
      # digit or an emoji, never punctuation.
      INITIAL = /[\p{L}\p{N}\p{Extended_Pictographic}\p{Regional_Indicator}]/
      # The original's person silhouette, shown with no photo and no name.
      PERSON = "M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"

      AGENT_RULES = [
        "Always pass name: (or alt:): it gives the initials, the tooltip and the accessible name; a link or button avatar needs one.",
        "status: with status_label: adds the corner dot and joins the label to the name (\"Jane Doe, Online\"); a label alone never names a link.",
        "tooltip: false when the avatar sits inside your own tooltip or hover card; a string replaces the name in it.",
        "href: renders a link, button: true a <button type=\"button\"> to wire (data: { action: }, commandfor:)."
      ].freeze

      # Only an avatar with a photo is wired: the controller hides a photo
      # that fails, so the layer under it shows.
      use_stimulus do
        on :photos do
          controller :"community--astryx-component-avatar" do
            register
          end
        end
      end

      option :name, :string, doc: "The person's name: the initials, the tooltip and the accessible name."
      option :alt, :string, doc: "The accessible name in place of the name; the tooltip still shows the name."
      option :src, :string, doc: "The photo's URL."
      option :fallback_src, :string, doc: "A second photo, shown when the first fails to load."
      option :size, ActiveModel::Type::Value.new, default: :md,
                                                  doc: "xsm, sm, md, lg or xl (20, 24, 36, 48, 128px), or a pixel size from " \
                                                       "16, 20, 24, 28, 32, 36, 40, 48, 60, 64, 72, 96, 128, 144 and 180."
      option :shape, :symbol, default: :circle, doc: "circle, rounded (the element radius) or square."
      option :status, :symbol, doc: "The corner dot: success (a filled dot), neutral (a ring) or error (a bar)."
      option :status_label, :string, doc: "What the dot means (\"Online\"); joined to the accessible name."
      option :status_icon, :symbol, doc: "A Lucide icon in the dot in place of its shape, from the 40px avatar up."
      option :tooltip, ActiveModel::Type::Value.new, default: true,
                                                     doc: "true shows the name above the avatar on hover and focus, a string " \
                                                          "shows that text, false shows none."
      option :href, :string, doc: "Renders the avatar as a link to here."
      option :target, :string, doc: "The link's target."
      option :rel, :string, doc: "The link's rel."
      option :button, :boolean, default: false, doc: "Renders a <button type=\"button\"> for an action wired to its click."
      option :grouped, :boolean, default: false,
                                 doc: "Set by a group: the ring in the background colour, the group's overlap, and no tab " \
                                      "stop of its own."

      validates :size, inclusion: { in: SIZES }
      validates :shape, inclusion: { in: SHAPES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true

      part "astryx-component-avatar", "The avatar's box: a div, or an <a> or a <button>, which with a tooltip is the " \
                                      "tooltip's trigger (slot tooltip-trigger)",
           states: {
             "data-size" => { condition: "always - the size as given", values: SIZES.map(&:to_s) },
             "data-shape" => { condition: "always - the shape", values: SHAPES.map(&:to_s) },
             "data-astryx-component-avatar-item" => "set on a link or button avatar, the hook a group finds",
             "data-grouped" => "set when grouped: is true"
           }
      part "astryx-component-avatar-status", "The corner dot (aria-hidden: its label is in the name)",
           states: {
             "data-variant" => { condition: "with a status", values: STATUSES.map(&:to_s) },
             "data-tier" => { condition: "with a status - the dot's size", values: TIERS.keys.map(&:to_s) }
           }

      # The avatar, the link or the button: a static avatar holds Poetry's
      # avatar inside a tooltip, a link or button sits inside one.
      # @api private
      def call
        return with_tooltip { |wiring| control(wiring) } if link? || button

        element_tag(:div, safe_join([ with_tooltip { |wiring| face(wiring) }, status_dot ].compact),
                    **root_attributes.symbolize_keys)
      end

      # The box's attributes: its size and shape as data attributes the
      # stylesheet reads, a link's or button's name, target and hook, and
      # the photo controller when there is a photo. A host's attributes win
      # over these; its actions join the controller's wiring.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-shape" => shape.to_s }
        attrs["data-grouped"] = "" if grouped
        if link? || button
          attrs["data-astryx-component-avatar-item"] = ""
          attrs["aria-label"] = accessible_name
          attrs.merge!(link? ? { "href" => href, "target" => target, "rel" => rel } : { "type" => "button" })
        end
        own = super(attrs.compact)
        photo? ? Poetry::Core::HTML::Attributes.merged(stimulus_attributes_for(:photos), own) : own
      end

      private

      def link? = href.present?

      def photo? = src.present? || fallback_src.present?

      # The link or the button around the picture. A tooltip's wiring comes
      # last, and its trigger slot replaces the avatar's.
      def control(wiring)
        own = wiring ? root_attributes.except("data-slot") : root_attributes
        attrs = Poetry::Core::HTML::Attributes.merged(own, wiring).symbolize_keys
        element_tag(link? ? :a : :button, safe_join([ face, status_dot ].compact), **attrs)
      end

      # Poetry's tooltip in the tooltip restyle, above the avatar 4px away
      # after a 200ms rest, as the original's; or the trigger alone.
      def with_tooltip(&block)
        return yield(nil) if tooltip_text.nil?

        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200, class: css(:tooltip),
                                                  content_class: css(:bubble))) do |tip|
          tip.with_trigger(compose: true) { |wiring| block.call(wiring) }
          tooltip_text
        end
      end

      # Poetry's avatar: role=img with the name when it stands alone, a
      # picture inside a link or button that carries the name. A tooltip on
      # a static avatar gives it a tab stop, outside a group.
      def face(wiring = nil)
        attrs = { class: css(:face) }
        attrs[:tabindex] = "0" if wiring && accessible_name && !grouped
        attrs = Poetry::Core::HTML::Attributes.merged(attrs, wiring).symbolize_keys if wiring
        label = link? || button ? nil : accessible_name
        render(Poetry::Ui::Avatar::Component.new(src: src.presence, label:, **attrs)) { fallback }
      end

      # The initials or the silhouette, with the second photo over them.
      def fallback
        parts = [ initials.empty? ? silhouette : content_tag(:span, initials, class: css(:initials)) ]
        parts << tag.img(src: fallback_src, alt: "", class: css(:fallback_image)) if fallback_src.present?
        safe_join(parts)
      end

      def silhouette
        tag.svg(tag.path(d: PERSON), viewBox: "0 0 24 24", fill: "currentColor", "aria-hidden": "true", class: css(:icon))
      end

      # The first letter, digit or emoji of the first and last words,
      # skipping punctuation; one word gives one initial.
      def initials
        @initials ||= begin
          found = name.to_s.split(/[[:space:]]+/).filter_map do |word|
            index = word.index(INITIAL)
            word[index..].grapheme_clusters.first if index
          end
          found.empty? ? "" : (found.size == 1 ? found.first : found.first + found.last).upcase
        end
      end

      # The name (or alt) with the status label after it, either alone, or
      # nil: an avatar with neither is decorative.
      def accessible_name
        return @accessible_name if defined?(@accessible_name)

        own = alt.presence || name.presence
        label = status_label.presence if status
        @accessible_name = own && label ? name_with_status(own, label) : own || label
      end

      def name_with_status(own, label)
        t("community.astryx_component_avatar.name_with_status", name: own, status: label, default: "%{name}, %{status}")
      end

      # The tooltip's text: the name, the host's string, or nil for none.
      def tooltip_text
        return @tooltip_text if defined?(@tooltip_text)

        text = tooltip.is_a?(String) ? tooltip : (name unless tooltip == false)
        @tooltip_text = text.to_s.strip.presence
      end

      def pixels = NAMED_SIZES.fetch(size, size)

      def tier
        if pixels <= 36 then :small
        elsif pixels <= 72 then :medium
        else :large
        end
      end

      # The corner dot: its colour and its shape, or the host's icon from
      # the medium tier up.
      def status_dot
        return unless status

        mark = status_icon && tier != :small ? status_icon_mark : glyph
        content_tag(:span, mark, class: css(:status), "data-slot": "astryx-component-avatar-status",
                                 "data-variant": status, "data-tier": tier, "aria-hidden": "true")
      end

      def status_icon_mark
        icon = render(Poetry::Ui::Icon::Component.new(name: status_icon, class: css(:status_svg)))
        content_tag(:span, icon, class: css(:status_icon))
      end

      # The ring or the bar, stroked in the dot's ink at the tier's weight.
      def glyph
        shape = GLYPHS[status]
        return unless shape

        field, stroke = TIERS.fetch(tier)
        mark = shape == :ring ? ring(field, stroke) : bar(field, stroke)
        tag.svg(mark, viewBox: "0 0 #{field} #{field}", width: field, height: field, fill: "none", "aria-hidden": "true",
                      "data-shape": shape, class: css(:glyph))
      end

      # A ring whose outer edge lands on the field's edge.
      def ring(field, stroke)
        mid = number(field / 2.0)
        tag.circle(cx: mid, cy: mid, r: number((field - stroke) / 2.0), fill: "none", stroke: "currentColor",
                   "stroke-width": number(stroke))
      end

      # A bar across three quarters of the field, its round caps inside.
      def bar(field, stroke)
        mid = number(field / 2.0)
        tag.line(x1: number((field * 0.125) + (stroke / 2.0)), y1: mid, x2: number((field * 0.875) - (stroke / 2.0)), y2: mid,
                 stroke: "currentColor", "stroke-width": number(stroke), "stroke-linecap": "round")
      end

      def number(value) = value.to_f.round(3).to_s.delete_suffix(".0")
    end
  end
end
