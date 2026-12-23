# frozen_string_literal: true

module Community
  module MotionPrimitivesAnimatedBackground
    # A row (or grid) of items sharing one background that slides to the
    # active item: the item clicked or, with hover: true, the item under the
    # pointer or keyboard focus. The server renders default_value: active
    # with the background in place; the slide is Poetry's layout group
    # (poetry-motion), timed by duration: or on spring:, and the fade in and
    # out is a CSS keyframe. Each item
    # carries data-checked="true" or "false", so its own classes can restyle
    # the active one (data-[checked=true]:text-foreground).
    #
    # Adapted from motion-primitives's animated-background (MIT, Copyright
    # (c) 2024 ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example Tabs whose background follows the click
    #   <%= motion_primitives_animated_background(default_value: "home", class: "flex gap-1",
    #         background_class: "rounded-lg bg-muted") do |tabs| %>
    #     <% %w[home about].each do |id| %>
    #       <% tabs.with_item(id: id, class: "px-2 py-0.5") { id.titleize } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      include Poetry::Motion::Options

      helper :motion_primitives_animated_background

      TAGS = %i[button div a].freeze

      AGENT_RULES = [
        "class: lays the items out (flex, grid) on the group; background_class: paints the moving background " \
        "(rounded-lg bg-muted); each with_item's class: styles the item, its data-checked state included.",
        "Click mode keeps the last clicked item active; hover: true follows pointer and focus and clears on leave.",
        "Each change dispatches community--motion-primitives-animated-background:change with { value } (an id or null)."
      ].freeze

      # The required slot, stated statically so checks can flag it unrendered.
      REQUIRED_SLOTS = { item: "at least one item" }.freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-animated-background" do
            register
            value :hover, from: :hover
            value :fade, from: :fade?
            action :choose, on: :click
            action :enter, on: :mouseover
            action :leave, on: :mouseout
            action :enter, on: :focusin
            action :leave, on: :focusout
          end
        end
        on :item do
          controller :"community--motion-primitives-animated-background" do
            target :item
          end
        end
        on :background do
          controller :"community--motion-primitives-animated-background" do
            target :background
          end
        end
      end

      renders_many :items,
                   doc: "One item, the block its content: id: (the original's data-id), as: :button (default), " \
                        ":a with href:, or :div; class: and other attributes go on the item.",
                   renders: lambda { |id:, as: :button, **attrs, &block|
                     unless TAGS.include?(as.to_sym)
                       raise ArgumentError, "MotionPrimitivesAnimatedBackground as: must be one of #{TAGS.join(", ")}"
                     end

                     entries << { id: id.to_s, as: as.to_sym, attrs: attrs, block: block }
                     nil
                   }

      option :default_value, :string, doc: "The id active on first render; none leaves every item at rest."
      option :hover, :boolean, default: false, doc: "Follows the pointer and keyboard focus instead of clicks."
      option :background_class, :string, doc: "Classes for the moving background (rounded-lg bg-muted)."

      motion_options duration: :normal, spring: nil

      part "motion-primitives-animated-background",
           "The controller's element, display: contents inside a poetry_layout_group that wears class:"
      part "motion-primitives-animated-background-item", "One item: relative inline-flex",
           states: { "data-checked" => "\"true\" on the active item, \"false\" on the rest" }
      part "motion-primitives-animated-background-background",
           "The background inside each item, shown on the active one only (a layout-group item)"
      part "motion-primitives-animated-background-content", "The item's content, above the background"

      # Enforces at least one item.
      # @api private
      def before_render
        raise ArgumentError, "MotionPrimitivesAnimatedBackground requires at least one with_item" unless items?

        ensure_motion_options!
      end

      def call
        render(Poetry::Motion::LayoutGroup::Component.new(animate:, duration:, spring:, class: @html_attributes[:class])) do
          element_tag(:div, **root_attributes(root_markup).merge("class" => css)) do
            safe_join(entries.map { |entry| item_tag(entry) })
          end
        end
      end

      private

      def entries
        @entries ||= []
      end

      def active?(entry) = default_value.present? && entry[:id] == default_value.to_s

      # The background fades in only from nothing, and only without a
      # default_value, as the original's initial opacity.
      def fade? = default_value.blank?

      def root_markup
        ms = { "fast" => 150, "normal" => 300, "slow" => 600 }.fetch(duration.to_s) { duration.to_s.to_i }
        { "style" => "--community-motion-primitives-animated-background-fade: #{ms}ms" }
      end

      def item_tag(entry)
        attrs = entry[:attrs].transform_keys(&:to_s)
        extra = attrs.delete("class")
        own = { "class" => css(:item, class: extra), "data-id" => entry[:id], "data-checked" => active?(entry).to_s }
        own["type"] = "button" if entry[:as] == :button
        own["aria-pressed"] = active?(entry).to_s if entry[:as] == :button && !hover
        element_tag(entry[:as], **element_attributes(:item, attrs.merge(own))) do
          safe_join([ background_tag(entry),
                     element_tag(:div, capture(&entry[:block]), **element_attributes(:content)) ])
        end
      end

      def background_tag(entry)
        attrs = { "class" => css(:background, class: background_class), "data-layout-id" => layout_id,
                  "aria-hidden" => "true", "hidden" => !active?(entry) }
        element_tag(:div, "", **element_attributes(:background, attrs))
      end

      # One id per instance: the original's background-<useId>.
      def layout_id
        @layout_id ||= poetry_instance_id("motion-primitives-animated-background")
      end
    end
  end
end
