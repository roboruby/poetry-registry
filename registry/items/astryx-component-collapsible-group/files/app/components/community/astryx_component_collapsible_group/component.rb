# frozen_string_literal: true

module Community
  module AstryxComponentCollapsibleGroup
    # Coordinates Collapsibles anywhere inside it. type: :single keeps one
    # open at a time: opening one closes the others, and closing the open
    # one leaves none. type: :multiple lets each open and close on its own.
    # value: names what is open at first, a string for single and a list
    # for multiple. The block takes the group: group.collapsible(value:,
    # label:) renders one disclosure in the Astryx collapsible look, open
    # when the group's value holds its own, and a host may put any markup
    # (a card, a stack) round each one.
    #
    # The group draws no box of its own: its root is a display: contents
    # element that carries the controller. With dividers: true it becomes
    # a column and draws a hairline above every collapsible but the first
    # (which, wrapped in a card each, is the first of its own card), and
    # density defaults to balanced. density: sets the trigger's block
    # padding to 4, 8 or 12px (compact, balanced, spacious) and the
    # panel's block-end padding to the same; without it, and without
    # dividers, the rows keep their unpadded look. chevron_position: :start
    # puts the chevron before the label, :end after it, and a single
    # collapsible's own chevron_position: wins.
    #
    # Adapted from Astryx's CollapsibleGroup (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Collapsible/CollapsibleGroup.tsx,
    # CollapsibleGroupContext.tsx and Collapsible.tsx at v0.7.22. Its
    # controlled value and onChange are the group's change event.
    #
    # @example An accordion with hairlines between the rows
    #   <%= astryx_component_collapsible_group(type: :single, value: "shipping", dividers: true) do |group| %>
    #     <%= group.collapsible(value: "shipping", label: "Shipping", label_size: :body) { "Free over $50." } %>
    #     <%= group.collapsible(value: "returns", label: "Returns", label_size: :body) { "Within 30 days." } %>
    #   <% end %>
    # @example Several open at once, each in its own card
    #   <%= astryx_component_collapsible_group(type: :multiple, value: %w[features pricing]) do |group| %>
    #     <%= poetry_card { group.collapsible(value: "features", label: "Features") { "Real-time editing." } } %>
    #     <%= poetry_card { group.collapsible(value: "pricing", label: "Pricing") { "Free for five editors." } } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_collapsible_group

      TYPES = %i[single multiple].freeze
      DENSITIES = %i[compact balanced spacious].freeze
      CHEVRONS = %i[start end].freeze
      LABEL_SIZES = %i[large body].freeze

      AGENT_RULES = [
        "Render every disclosure with group.collapsible(value:, label:) { panel }, each with its own value.",
        "A collapsible opens only when the group's value: holds its value; the original's default-open is value:.",
        "Use type: :single for an accordion and :multiple to let several stay open.",
        "dividers: true is for bare rows on one surface; give card-wrapped rows none, each card separates itself.",
        "label_size: :body (14px) is for rows that share a surface; the default :large is a heading of its own surface."
      ].freeze

      requires_content "the collapsibles: group.collapsible(value:, label:) for each"

      use_stimulus do
        on :root do
          controller(:"community--astryx-component-collapsible-group") do
            register
            action :changed, on: :"poetry:state-change"
          end
        end
      end

      option :type, :symbol, default: :single,
                             doc: "single closes the others when one opens; multiple lets any number stay open."
      option :value, ActiveModel::Type::Value.new,
             doc: "What is open at first: a string for single, a list of strings for multiple."
      option :dividers, :boolean, default: false,
                                  doc: "A column with a hairline above every collapsible but the first; density defaults to balanced."
      option :density, :symbol,
             doc: "compact, balanced or spacious: the rows' block padding of 4, 8 or 12px. Unset, the rows are unpadded."
      option :chevron_position, :symbol, default: :end,
                                         doc: "start puts the chevron before the label, end after it."

      validates :type, inclusion: { in: TYPES }
      validates :density, inclusion: { in: DENSITIES }, allow_nil: true
      validates :chevron_position, inclusion: { in: CHEVRONS }

      part "astryx-component-collapsible-group", "The root: a display: contents element that carries the controller, a column with dividers",
           states: {
             "data-type" => { condition: "always", values: TYPES.map(&:to_s) },
             "data-density" => { condition: "set with density: or dividers:", values: DENSITIES.map(&:to_s) },
             "data-dividers" => "set when dividers: is true",
             "data-chevron-position" => { condition: "always", values: CHEVRONS.map(&:to_s) }
           }
      part "astryx-component-collapsible-group-item", "One collapsible's root, with its value in data-value",
           states: {
             "data-density" => { condition: "set with density: or dividers:", values: DENSITIES.map(&:to_s) },
             "data-divided" => "set when the group draws dividers"
           }

      # Runs the block first, so the collapsibles are there to render.
      # @api private
      def before_render
        ensure_content!
      end

      # The root round the collapsibles the block renders.
      # @api private
      def call
        element_tag(:div, content, **root_attributes)
      end

      # One collapsible of the group: Poetry's collapsible in the Astryx
      # look, open when the group's value holds its value. The block is the
      # panel.
      # @param value [String] this collapsible's identity within the group
      # @param label [String] the trigger's text
      # @param disabled [Boolean] locks it shut or open
      # @param chevron_position [Symbol, nil] :start or :end, over the group's
      # @param label_size [Symbol] :large (17px, the heading of a surface) or :body (14px, a row)
      # @return [ActiveSupport::SafeBuffer] the collapsible
      def collapsible(value:, label:, disabled: false, chevron_position: nil, label_size: :large, &block)
        position = (chevron_position || self.chevron_position).to_sym
        raise ArgumentError, "astryx_component_collapsible_group collapsible chevron_position: must be one of #{CHEVRONS.inspect}" unless CHEVRONS.include?(position)
        raise ArgumentError, "astryx_component_collapsible_group collapsible label_size: must be one of #{LABEL_SIZES.inspect}" unless LABEL_SIZES.include?(label_size.to_sym)

        trigger = trigger_parts(label, position, label_size.to_sym)
        item = Poetry::Ui::Collapsible::Component.new(open: open?(value), disabled:, **item_attributes(value))
        item.with_trigger(variant: :ghost) { trigger }
        render(item, &block)
      end

      # The root's attributes: the mode and the presentation as data.
      def root_attributes
        attrs = { "data-type" => type.to_s, "data-chevron-position" => chevron_position.to_s }
        attrs["data-dividers"] = "true" if dividers
        attrs["data-density"] = resolved_density.to_s if resolved_density
        super(attrs)
      end

      private

      # The density the rows take: the given one, else balanced with dividers.
      def resolved_density = density || (dividers ? :balanced : nil)

      def open?(item_value) = Array(value).map(&:to_s).include?(item_value.to_s)

      def item_attributes(item_value)
        attrs = { "data-slot": "collapsible", "data-astryx-component-collapsible-group-item": "", "data-value": item_value.to_s }
        attrs[:"data-density"] = resolved_density.to_s if resolved_density
        attrs[:"data-divided"] = "true" if dividers
        attrs
      end

      # The label and the chevron, in the order the position puts them: a
      # trailing chevron points down, a leading one points into the row.
      def trigger_parts(label, position, label_size)
        text = element_tag(:span, label, class: ("text-sm" if label_size == :body))
        chevron = render(Poetry::Ui::Icon::Component.new(name: position == :start ? :"chevron-right" : :"chevron-down"))
        safe_join(position == :start ? [ chevron, text ] : [ text, chevron ])
      end
    end
  end
end
