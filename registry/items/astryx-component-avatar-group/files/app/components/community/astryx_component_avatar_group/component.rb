# frozen_string_literal: true

module Community
  module AstryxComponentAvatarGroup
    # A row of overlapping avatars with an optional "+N" indicator for the
    # people not shown. The block takes the group: group.avatar(...) renders
    # an avatar at the group's size and shape (the group's always win), with
    # the ring in the background colour and the group's overlap, and
    # group.overflow(count:) renders the indicator: a circle for a short
    # count that grows into a pill for a long one, named "5 more", a button
    # when it acts. The row is role="group" named "Avatars" unless label:
    # names it.
    #
    # Avatars that are links or buttons (and an overflow button) share one
    # Tab stop: Tab lands on the first, the arrow keys move focus and the
    # stop between them and wrap (Left and Right swap under dir="rtl"), Home
    # and End go to the ends, and a keyboard hint is read through
    # aria-describedby. A static row has neither.
    #
    # Adapted from Astryx's AvatarGroup and AvatarGroupOverflow (MIT,
    # Copyright (c) 2026 Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/AvatarGroup/AvatarGroup.tsx and
    # AvatarGroupOverflow.tsx at v0.7.22, with its focus order from
    # hooks/useListFocus.ts.
    #
    # @example A team with the rest counted
    #   <%= astryx_component_avatar_group(size: :lg, label: "Team members") do |group| %>
    #     <%= group.avatar(name: "Alex Daniels", src: alex.avatar_url) %>
    #     <%= group.avatar(name: "Ann Smith", src: ann.avatar_url) %>
    #     <%= group.overflow(count: 12) %>
    #   <% end %>
    # @example Links, and an overflow button wired to an action
    #   <%= astryx_component_avatar_group(size: :lg, label: "Reviewers") do |group| %>
    #     <%= group.avatar(name: "Alex Daniels", href: person_path(alex)) %>
    #     <%= group.overflow(count: 15, button: true, data: { action: "reviewers#show" }) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_avatar_group

      SIZES = Community::AstryxComponentAvatar::Component::SIZES
      SHAPES = Community::AstryxComponentAvatar::Component::SHAPES

      AGENT_RULES = [
        "Render the avatars in the block with group.avatar(...) and slice the list yourself; the group shows exactly what it is given.",
        "Never pass size: or shape: to group.avatar: the group's win. Put them on the group.",
        "group.overflow(count:) takes the real hidden count; text: only changes what is shown, never the accessible name.",
        "label: names the group for who it holds (\"Reviewers\"); it defaults to \"Avatars\"."
      ].freeze

      requires_content "the avatars: group.avatar(...) and at most one group.overflow(count:)"

      use_stimulus do
        on :root do
          controller :"community--astryx-component-avatar-group" do
            register
            action :keydown, on: :keydown
            action :repair, on: :focusin
            action :morphed, on: :"turbo:morph-element"
          end
        end
      end

      option :size, ActiveModel::Type::Value.new, default: :md,
                                                  doc: "xsm, sm, md, lg or xl (20, 24, 36, 48, 128px) or a pixel size, " \
                                                       "for every avatar and the overflow indicator."
      option :shape, :symbol, default: :circle, doc: "circle, rounded or square, for every avatar and the overflow indicator."
      option :label, :string, doc: "The group's accessible name; \"Avatars\" when unset."

      validates :size, inclusion: { in: SIZES }
      validates :shape, inclusion: { in: SHAPES }

      part "astryx-component-avatar-group", "The role=group row, an inline flex box that pads its start by the overlap",
           states: {
             "data-size" => { condition: "always - the size as given", values: SIZES.map(&:to_s) },
             "data-shape" => { condition: "always - the shape", values: SHAPES.map(&:to_s) }
           },
           vars: {
             "--astryx-component-avatar-group-overlap" => "The negative start margin of every avatar, a quarter of the size, set by data-size",
             "--astryx-component-avatar-group-size" => "The avatar size in px, set by data-size"
           }
      part "astryx-component-avatar-group-overflow", "The \"+N\" indicator: a span (role=img) or, when it acts, a <button>",
           states: {
             "data-size" => "the group's size", "data-shape" => "the group's shape",
             "data-astryx-component-avatar-item" => "set on a button, the hook the arrow keys find"
           }

      # Raises without avatars.
      # @api private
      def before_render
        ensure_content!
      end

      # The row, then the keyboard hint when an avatar or the overflow acts.
      # The block runs first, so it can say whether anything does.
      # @api private
      def call
        row = content
        hint = interactive? ? render(hint_element) { hint_text } : nil
        element_tag(:div, safe_join([ row, hint ].compact), **root_attributes)
      end

      # An avatar at the group's size and shape, ringed and overlapped. The
      # options are the avatar's; size: and shape: are ignored.
      # @param options [Hash] astryx_component_avatar's options
      # @return [ActiveSupport::SafeBuffer] the avatar
      def avatar(**options)
        @interactive = true if options[:href].present? || options[:button]
        render(Community::AstryxComponentAvatar::Component.new(**options, size:, shape:, grouped: true))
      end

      # The "+N" indicator for the people not shown, in the group's size and
      # shape. count: is the hidden count (below 0 reads as 0); text: shows
      # other short text ("12+") while the name still says the count;
      # button: true renders a <button type="button"> to wire with data:,
      # commandfor: and command:. label: replaces the name ("5 more").
      # @param count [Integer] how many avatars are hidden
      # @param text [String, nil] what to show instead of "+N"
      # @param button [Boolean] whether it acts
      # @param label [String, nil] the accessible name
      # @param attributes [Hash] the element's own attributes (class, id, data, aria)
      # @return [ActiveSupport::SafeBuffer] the indicator
      def overflow(count:, text: nil, button: false, label: nil, **attributes)
        hidden = [ count.to_i, 0 ].max
        own = { "aria-label" => label.presence || overflow_name(hidden), "data-size" => size.to_s, "data-shape" => shape.to_s }
        if button
          @interactive = true
          own.merge!("type" => "button", "data-astryx-component-avatar-item" => "")
        else
          own["role"] = "img"
        end
        element_tag(button ? :button : :span, text.presence || "+#{hidden}", **element_attributes(:overflow, own.merge(attributes.stringify_keys)))
      end

      # The root's attributes: its name, its size and shape as data, and the
      # hint that describes it when something acts.
      # @api private
      def root_attributes
        own = { "role" => "group", "aria-label" => label.presence || default_label, "data-size" => size.to_s, "data-shape" => shape.to_s }
        merged = super(own)
        return merged unless interactive?

        merged.merge("aria-describedby" => [ merged["aria-describedby"], hint_id ].compact.join(" "))
      end

      private

      def interactive? = @interactive == true

      def hint_id = @hint_id ||= "#{poetry_instance_id("astryx-component-avatar-group")}-hint"

      def hint_element = Community::AstryxComponentVisuallyHidden::Component.new(id: hint_id)

      def hint_text
        t("community.astryx_component_avatar_group.keyboard_hint", default: "Use arrow keys to move between avatars")
      end

      def default_label = t("community.astryx_component_avatar_group.label", default: "Avatars")

      def overflow_name(hidden)
        t("community.astryx_component_avatar_group.overflow", count: ActiveSupport::NumberHelper.number_to_delimited(hidden),
                                                              default: "%{count} more")
      end
    end
  end
end
