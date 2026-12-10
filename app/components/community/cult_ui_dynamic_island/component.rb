# frozen_string_literal: true

module Community
  module CultUiDynamicIsland
    # An iOS-style dynamic island: a black pill that springs between size
    # presets (width, height and corner) and shows the content given for
    # each size, or the fallback for a size with none. The server renders
    # every size's content and shows the one for the size the island rests
    # at; the controller shows another when the size changes.
    #
    # queue: is the original's scheduled animation: steps of a size and a
    # delay in milliseconds, each counted after the step before. The server
    # renders where the queue ends; with motion on, the island grows from
    # nothing to size: on load and plays the queue, the command buttons that
    # name it disabled until the last step. A button with commandfor: the
    # island's id and command: "--cycle" steps to the next size of cycle:
    # (the states' sizes in order unless given), and "--size" sets the
    # button's value; a size equal to the current or the previous one is
    # ignored, as the original's setSize ignores it. An element with
    # data-cult-ui-dynamic-island-for: the id and
    # data-cult-ui-dynamic-island-show: "size" or "previous" shows that size.
    #
    # Inside a state, dynamic_title, dynamic_description and dynamic_div
    # mark the parts that play the original's entrance when the size
    # changes: a title or a description grows from nothing and fades in, a
    # div grows from 0.9 and fades in, and the state's own box rises from
    # 0.9 and 5px lower when the island showed no content before.
    #
    # Adapted from cult-ui's dynamic-island (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version is a provider, a context hook and motion components; here the
    # size is the controller's, set by the queue, by command buttons or by a
    # morph that renders another size:, and each change dispatches
    # community--cult-ui-dynamic-island:change.
    #
    # @example An island that plays two sizes and cycles on a button
    #   <%= poetry_button(command: "--cycle", commandfor: "island") { "Next" } %>
    #   <%= cult_ui_dynamic_island(id: "island", queue: [ [ :compact, 800 ], [ :large, 1200 ] ]) do |island| %>
    #     <% island.with_state(size: :compact, class: "flex h-full items-center justify-center") do %>
    #       <%= island.dynamic_title(class: "text-white") { "Now playing" } %>
    #     <% end %>
    #     <% island.with_state(size: :large, class: "flex h-full items-center justify-center") do %>
    #       <%= island.dynamic_description(class: "text-white") { "Up next" } %>
    #     <% end %>
    #     <% island.with_fallback(class: "flex h-full items-center justify-center text-white") { "Idle" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_dynamic_island

      CONTROLLER = :"community--cult-ui-dynamic-island"
      # The original's size presets, by its names; each one's width, aspect
      # ratio and corner are in the item's stylesheet.
      SIZES = %w[reset empty default compact compactLong large long minimalLeading minimalTrailing
                 compactMedium medium tall ultra massive].freeze

      AGENT_RULES = [
        "size: and every size in queue:, cycle: and with_state(size:) is one of the original's presets: reset, " \
        "empty, default, compact, compactLong (or :compact_long), large, long, minimalLeading, minimalTrailing, " \
        "compactMedium, medium, tall, ultra, massive.",
        "The island is black in every scheme and its content renders as on a dark surface: give text white or " \
        "light colours (text-white), and theme tokens inside resolve to their dark values.",
        "queue: is [[size, delay_ms], ...] or [{ size:, delay: }, ...]; the server renders its last step, and the " \
        "page plays it from size: on load with motion on.",
        "Wrap content that should enter on a change in island.dynamic_title, island.dynamic_description or " \
        "island.dynamic_div inside a with_state block; anything else appears at once."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :size, from: :current_size
            value :previous, from: :previous_size
            value :start, from: :start_size, if: -> { queue_steps.any? }
            value :queue, from: :queue_json, if: -> { queue_steps.any? }
            value :cycle, from: :cycle_json
            action :command, on: :command
          end
        end
        on :island do
          controller(CONTROLLER) { target :island }
        end
        on :state do
          controller(CONTROLLER) { target :state }
        end
        on :fallback do
          controller(CONTROLLER) { target :fallback }
        end
      end

      renders_many :states, doc: "The content for one size (size:), the block its markup; class: and other " \
                                 "attributes go on its box, which fills the island.",
                            renders: lambda { |size:, **attrs, &block|
                              state_entries << { size: size, attrs: attrs, block: block }
                              nil
                            }

      renders_one :fallback, doc: "The content for every size without a state; class: and other attributes go on its box.",
                             renders: lambda { |**attrs, &block|
                               @fallback_entry = { attrs: attrs, block: block }
                               nil
                             }

      option :size, :symbol, default: :default,
                             doc: "The island's size at first; with queue:, the size the queue starts from."
      option :queue, ActiveModel::Type::Value.new, default: [].freeze,
                                                   doc: "Steps played on load: [size, delay in ms] pairs or " \
                                                        "{ size:, delay: } hashes, each delay after the step before."
      option :cycle, ActiveModel::Type::Value.new,
             doc: "The sizes a --cycle command steps through, in order; the states' sizes when blank."

      part "cult-ui-dynamic-island", "The box that centres the island; the controller rides here",
           states: {
             "data-size" => { condition: "always - the island's size", values: SIZES },
             "data-previous" => { condition: "always - the size before it", values: SIZES },
             "data-same" => "the size equals the one before (the parts rest hidden, as in the original)",
             "data-instant" => "for one frame on load, while the island starts from nothing"
           }
      part "cult-ui-dynamic-island-island", "The black pill, sized by the root's data-size; tokens inside resolve dark"
      part "cult-ui-dynamic-island-state", "One size's content, hidden unless the island is at its size",
           states: { "data-entering" => "container or parts: the entrance it plays, set by the controller" }
      part "cult-ui-dynamic-island-fallback", "The content for sizes without a state"
      part "cult-ui-dynamic-island-title", "A title that grows from nothing and fades in when its size comes"
      part "cult-ui-dynamic-island-description", "A description that grows from nothing and fades in"
      part "cult-ui-dynamic-island-div", "A box that grows from 0.9 and fades in"

      # Raises for a size the island lacks and a step without a delay.
      def before_render
        content
        given = [ size, *queue_steps.pluck("size"), *Array(cycle), *state_entries.pluck(:size) ]
        unknown = given.map { name_of(_1) }.uniq - SIZES
        raise ArgumentError, "CultUiDynamicIsland takes the sizes #{SIZES.join(", ")}; got #{unknown.join(", ")}" if unknown.any?
      end

      def call
        element_tag(:div, **root_attributes(root_markup)) do
          parts = state_entries.map { state_tag(_1) }
          parts << fallback_tag if @fallback_entry
          element_tag(:div, parts.empty? ? "" : safe_join(parts), **element_attributes(:island))
        end
      end

      # A title that plays the original's entrance when its size comes: it
      # grows from nothing and fades in on the spring.
      #
      # @param text [String, nil] the words, or a block
      # @param tag [Symbol] its element
      # @param attributes [Hash] its own attributes
      # @return [ActiveSupport::SafeBuffer] the title
      def dynamic_title(text = nil, tag: :h3, **attributes, &) = dynamic_part(:title, tag, text, attributes, &)

      # A description that plays the same entrance as a title.
      #
      # @param text [String, nil] the words, or a block
      # @param tag [Symbol] its element
      # @param attributes [Hash] its own attributes
      # @return [ActiveSupport::SafeBuffer] the description
      def dynamic_description(text = nil, tag: :p, **attributes, &) = dynamic_part(:description, tag, text, attributes, &)

      # A box that grows from 0.9 and fades in when its size comes.
      #
      # @param text [String, nil] its content, or a block
      # @param tag [Symbol] its element
      # @param attributes [Hash] its own attributes
      # @return [ActiveSupport::SafeBuffer] the box
      def dynamic_div(text = nil, tag: :div, **attributes, &) = dynamic_part(:div, tag, text, attributes, &)

      private

      def state_entries = (@state_entries ||= [])

      # The original's names: a snake_case symbol is the camelCase preset.
      def name_of(value) = value.to_s.camelize(:lower)

      def start_size = name_of(size)

      # The queue as the controller reads it, sizes by their preset names.
      def queue_steps
        @queue_steps ||= Array(queue).map do |step|
          given, delay = step.is_a?(Hash) ? step.with_indifferent_access.values_at(:size, :delay) : step
          raise ArgumentError, "CultUiDynamicIsland queue: each step needs a delay of 0 or more ms" if delay.nil? || delay.to_i.negative?

          { "size" => name_of(given), "delay" => delay.to_i }
        end
      end

      # Where the island rests: the queue's last step, or size:.
      def current_size = queue_steps.last&.fetch("size") || start_size

      # The size before it: the step before the last (size: when the queue
      # has one step), or empty, the original's first previous size.
      def previous_size
        return "empty" if queue_steps.empty?

        queue_steps.size > 1 ? queue_steps[-2]["size"] : start_size
      end

      def queue_json = queue_steps.to_json

      def cycle_json
        sizes = cycle.presence ? Array(cycle) : state_entries.pluck(:size)
        sizes.map { name_of(_1) }.uniq.to_json
      end

      def root_markup
        markup = { "data-size" => current_size, "data-previous" => previous_size }
        markup["data-same"] = true if current_size == previous_size
        markup
      end

      def shown_state = state_entries.find { name_of(_1[:size]) == current_size }

      def state_tag(entry)
        attrs = entry[:attrs].transform_keys(&:to_s)
        own = { "class" => css(:state, class: attrs.delete("class")), "data-size" => name_of(entry[:size]),
                "hidden" => !entry.equal?(shown_state) }
        element_tag(:div, capture(&entry[:block]), **element_attributes(:state, attrs.merge(own)))
      end

      def fallback_tag
        attrs = @fallback_entry[:attrs].transform_keys(&:to_s)
        own = { "class" => css(:fallback, class: attrs.delete("class")), "hidden" => !shown_state.nil? }
        element_tag(:div, capture(&@fallback_entry[:block]), **element_attributes(:fallback, attrs.merge(own)))
      end

      # A part with its slot, the caller's classes after the dictionary's.
      def dynamic_part(part, tag, text, attributes, &block)
        words = block ? helpers.capture(&block) : text.to_s
        attributes = attributes.transform_keys(&:to_s)
        own = { "class" => css(part, class: attributes.delete("class")) }
        element_tag(tag, words, **element_attributes(part, attributes.merge(own)))
      end
    end
  end
end
