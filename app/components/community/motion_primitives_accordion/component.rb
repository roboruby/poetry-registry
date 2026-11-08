# frozen_string_literal: true

module Community
  module MotionPrimitivesAccordion
    # An accordion that keeps one section open at a time and lets the open
    # one close again. A panel opens by growing its height while its content
    # fades in (effect: :fade, the original's default variants), or fades in
    # while scaling up from 70% (effect: :scale, the original's custom
    # variants demo); closing runs the same motion back. The chevron points
    # up while closed and turns down when its section opens.
    #
    # It composes Poetry's accordion (type: :single, collapsible: true), so
    # the open-set machine, the measured height, keyboard roving and the
    # region labelling are Poetry's; this item adds the fade and scale on
    # the panel's content and the chevron's direction. Reduced motion keeps
    # the open and closed states and drops the fade and scale.
    #
    # Adapted from Motion-Primitives' accordion (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example Three sections, the first open
    #   <%= motion_primitives_accordion(open: "getting-started") do |accordion| %>
    #     <% accordion.with_item(value: "getting-started", title: "Getting Started") do %>
    #       <p class="text-muted-foreground">Install and set up.</p>
    #     <% end %>
    #     <% accordion.with_item(value: "advanced", title: "Advanced Usage") { "Variants and transitions." } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_accordion

      EFFECTS = %i[fade scale].freeze

      AGENT_RULES = [
        "Items via with_item(value:, title:) { panel content }; value is the open-state key.",
        "One section is open at a time and its own trigger closes it again; open: names the section " \
        "rendered open on load.",
        "effect: :fade grows the height and fades the content in; :scale also scales it up from 70%."
      ].freeze

      # The required slot, stated statically so checks can flag it unrendered.
      REQUIRED_SLOTS = { item: "at least one item" }.freeze

      renders_many :items,
                   doc: "One section: value: (its open-state key), title: (the trigger's text) and a block " \
                        "of panel content; class: lands on the section.",
                   renders: lambda { |value:, title:, **attrs, &block|
                     sections << { value: value.to_s, title: title, attrs: attrs, body: block }
                     nil
                   }

      option :open, ActiveModel::Type::Value.new, doc: "The value of the section rendered open on load; " \
                                                       "none by default."
      option :effect, :symbol, default: :fade, doc: "How a panel enters and leaves: :fade (height and " \
                                                    "opacity) or :scale (height, opacity and scale)."

      validates :effect, inclusion: { in: EFFECTS }

      part "motion-primitives-accordion", "The wrapper around Poetry's accordion; its data-effect picks " \
                                          "the panel motion",
           states: { "data-effect" => { condition: "always - the panel motion", values: %w[fade scale] } }

      # Enforces at least one item.
      # @api private
      def before_render
        raise ArgumentError, "MotionPrimitivesAccordion requires at least one with_item" unless items?
      end

      # The root's attributes: the effect hook over the core default.
      def root_attributes
        super({ "data-effect" => effect.to_s })
      end

      private

      # The section definitions in declaration order.
      def sections
        @sections ||= []
      end

      # The open value as the list Poetry's accordion takes.
      def open_values
        Array(open).first(1).map(&:to_s)
      end

      # Poetry's accordion, single and collapsible, with every section.
      def accordion
        bodies = sections.map { |section| section[:body] ? capture(&section[:body]) : "" }
        render(Poetry::Ui::Accordion::Component.new(type: :single, collapsible: true, open: open_values,
                                                     class: css(:accordion))) do |list|
          sections.each_with_index do |section, index|
            attrs = section[:attrs].dup
            list.with_item(value: section[:value], title: section[:title],
                           class: css(:item, class: attrs.delete(:class)), **attrs) { bodies[index] }
          end
        end
      end
    end
  end
end
