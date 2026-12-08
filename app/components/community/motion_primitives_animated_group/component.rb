# frozen_string_literal: true

module Community
  module MotionPrimitivesAnimatedGroup
    # A group whose items enter one after another. The server renders every
    # item in place; when the group connects, a controller plays the chosen
    # preset on each item, starting a step after the last; given the
    # original's variants: instead, each item runs from its hidden variant
    # to its visible one, on that variant's transition. Reduced motion,
    # a Turbo cache preview and a restore visit leave the items where they
    # are. The group and its items are plain elements, laid out by the
    # host's classes.
    #
    # Adapted from Motion-Primitives' animated-group (MIT),
    # https://github.com/ibelick/motion-primitives.
    #
    # @example Cards that bounce in
    #   <%= motion_primitives_animated_group(preset: :bounce, class: "grid grid-cols-3 gap-3") do |group| %>
    #     <% group.with_item { "One" } %>
    #     <% group.with_item { "Two" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_animated_group

      PRESETS = %w[fade slide scale blur blur-slide zoom flip bounce rotate swing].freeze
      TAGS = %i[div ul ol section nav span].freeze
      ITEM_TAGS = %i[div li section article span].freeze

      AGENT_RULES = [
        "Each with_item block is one animated child; a group of cards, list rows or logos is the use. The group is the finished state, so it reads right without JavaScript.",
        "preset: picks the effect (fade, slide, scale, blur, blur-slide, zoom, flip, bounce, rotate, swing); step: is the seconds between items. Use as: :ul with item_as: :li for a list.",
        "variants: takes the original's { item: { hidden:, visible: }, container: { hidden:, visible: } }: visible's transition: times each item, and container's visible transition: staggerChildren and delayChildren order them."
      ].freeze

      REQUIRED_SLOTS = { item: "at least one item" }.freeze
      SLOT_REQUIRED_CONTENT = { item: "the animated content" }.freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-animated-group" do
            register
            value :preset, from: :preset_name
            value :step, from: :step_ms
            value :variants, from: :variants_json, if: -> { variants.present? }
          end
        end
      end

      renders_many :items,
                   doc: "One animated child of the group, as the block.",
                   renders: lambda { |&block|
                     raise ArgumentError, "MotionPrimitivesAnimatedGroup with_item requires a content block" unless block

                     entries << block
                     nil
                   }

      option :preset, :symbol, default: :fade, doc: "The effect each item plays: fade, slide, scale, blur, blur-slide, zoom, flip, bounce, rotate or swing."
      option :as, :symbol, default: :div, doc: "The element the group renders as."
      option :item_as, :symbol, default: :div, doc: "The element each item renders as; li inside a ul or ol."
      option :step, :float, default: 0.1, doc: "Seconds between one item's start and the next."
      option :variants, ActiveModel::Type::Value.new,
             doc: "The original's variants, { item: { hidden:, visible: }, container: { hidden:, visible: } }, in the " \
                  "original's keys (opacity, x, y, scale, rotateX, filter; a transition: in visible). Each item runs from " \
                  "hidden to visible; container's visible transition: staggerChildren and delayChildren order them. " \
                  "Without item the preset plays; without container the group fades in a step apart."

      validates :as, inclusion: { in: TAGS }
      validates :item_as, inclusion: { in: ITEM_TAGS }
      validate :preset_known
      validate :variants_shape

      part "motion-primitives-animated-group", "The group; its items enter in order"
      part "motion-primitives-animated-group-item", "One animated child"

      def before_render
        raise ArgumentError, "MotionPrimitivesAnimatedGroup requires at least one with_item" unless items?
      end

      private

      def entries = (@entries ||= [])

      def preset_name = preset.to_s.tr("_", "-")

      def step_ms = (step.to_f * 1000).round

      def variants_json = camelized(variants).to_json

      # The original's keys, given in either case: rotate_x is rotateX, stagger_children staggerChildren.
      def camelized(value)
        case value
        when Hash then value.to_h { |key, inner| [ key.to_s.camelize(:lower), camelized(inner) ] }
        when Array then value.map { camelized(_1) }
        else value
        end
      end

      def variants_shape
        return if variants.nil?
        return if variants.is_a?(Hash) && variants.all? { |key, value| %w[item container].include?(key.to_s) && value.is_a?(Hash) }

        errors.add(:variants, "must be a hash of item: and container:, each a hash of hidden: and visible:")
      end

      def preset_known
        errors.add(:preset, "must be one of #{PRESETS.join(", ")}") unless PRESETS.include?(preset.to_s.tr("_", "-"))
      end
    end
  end
end
