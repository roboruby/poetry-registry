# frozen_string_literal: true

module Community
  module MotionPrimitivesTransitionPanel
    # A stack of panels that shows one at a time: picking another fades,
    # slides and blurs the current one out while the next comes in. The
    # server renders the panel at active_index: with every other one
    # hidden, and the triggers (with_trigger to: an index, :next or
    # :previous) show their pressed or disabled state from the same index.
    # A Stimulus controller swaps the panels on click; the entry and exit
    # are CSS keyframes, the exiting panel lifted out of flow (the
    # original's popLayout). With animate_height: the panels' box eases from
    # the old panel's height to the new one's on the same timing, as the
    # original's card demo does by measuring its content. Reduced motion
    # swaps at once.
    #
    # Adapted from motion-primitives/transition-panel (MIT, Copyright (c)
    # 2024 ibelick), https://github.com/ibelick/motion-primitives. The
    # original is a controlled AnimatePresence the host drives with its own
    # activeIndex state and motion variants; here the index is the
    # controller's, the host's buttons are triggers, and the enter, center
    # and exit variants become enter_from:, exit_to: and blur: (center is
    # the panel at rest). directional: swaps enter and exit when the index
    # goes back, the original's custom={direction}.
    #
    # @example Tabs over three panels
    #   <%= motion_primitives_transition_panel(viewport_class: "overflow-hidden") do |panel| %>
    #     <% %w[One Two Three].each_with_index do |name, index| %>
    #       <% panel.with_trigger(to: index, class: "px-3 py-1") { name } %>
    #       <% panel.with_panel { tag.p(name) } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      include Poetry::Motion::Options

      helper :motion_primitives_transition_panel

      POSITIONS = %i[before after].freeze
      STEPS = %i[next previous].freeze
      VAR = "--community-motion-primitives-transition-panel"

      AGENT_RULES = [
        "Each with_panel block is one panel, in order; active_index: picks the one rendered (zero-based).",
        "with_trigger(to:) is a button: to: an index shows that panel (aria-pressed), :next and :previous step " \
        "(disabled at the ends). Triggers sit together in the controls row, before or after the panels (controls:).",
        "enter_from: and exit_to: are CSS translate values (\"0 -50px\", \"100% 0\"), the original's variants. " \
        "Each change dispatches community--motion-primitives-transition-panel:change with { index }."
      ].freeze

      REQUIRED_SLOTS = { panel: "at least one panel" }.freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-transition-panel" do
            register
            value :index, from: :current_index
            value :animate
            value :animate_height
            action :show, on: :click
          end
        end
        on :trigger do
          controller :"community--motion-primitives-transition-panel" do
            target :trigger
          end
        end
        on :panel do
          controller :"community--motion-primitives-transition-panel" do
            target :panel
          end
        end
      end

      renders_many :panels, doc: "One panel, the block its content; class: and other attributes go on it.",
                            renders: lambda { |**attrs, &block|
                              panel_entries << { attrs: attrs, block: block }
                              nil
                            }

      renders_many :triggers,
                   doc: "A button in the controls row: to: an index, :next or :previous; the block is its label.",
                   renders: lambda { |to:, **attrs, &block|
                     step = to.is_a?(Integer) ? to : to.to_sym
                     unless step.is_a?(Integer) || STEPS.include?(step)
                       raise ArgumentError,
                             "MotionPrimitivesTransitionPanel trigger to: must be an index, :next or :previous"
                     end

                     trigger_entries << { to: step, attrs: attrs, block: block }
                     nil
                   }

      option :active_index, :integer, default: 0, doc: "The panel shown on first render (zero-based)."
      option :enter_from, :string, default: "0 -50px", doc: "Where an entering panel starts, a CSS translate value."
      option :exit_to, :string, default: "0 50px", doc: "Where an exiting panel ends, a CSS translate value."
      option :blur, :string, default: "4px", doc: "The blur at both ends of the move (0px for none)."
      option :animate_height, :boolean, default: false,
                                        doc: "Eases the panels' box from the old panel's height to the new one's."
      option :directional, :boolean, default: false,
                                     doc: "Going back swaps enter_from and exit_to, so the panels slide the other way."
      option :controls, :symbol, default: :before, doc: "Where the triggers' row sits: before or after the panels."
      option :controls_class, :string, doc: "Classes for the triggers' row (flex gap-2 by default)."
      option :viewport_class, :string,
             doc: "Classes for the panels' box (the original's className), e.g. overflow-hidden border-t."

      validates :controls, inclusion: { in: POSITIONS }

      motion_options duration: :normal, easing: :standard

      part "motion-primitives-transition-panel", "The root: the controls row and the panels' box",
           states: { "data-direction" => "forward or backward, the last change (controller-written)" }
      part "motion-primitives-transition-panel-controls", "The row of triggers"
      part "motion-primitives-transition-panel-trigger", "One trigger button",
           states: { "data-active" => "\"true\" on the index trigger of the shown panel" }
      part "motion-primitives-transition-panel-viewport", "The relative box the panels stack in"
      part "motion-primitives-transition-panel-panel", "One panel, hidden unless shown",
           states: { "data-entering" => "the entry keyframe is running",
                     "data-exiting" => "the exit keyframe is running; the panel is out of flow" }

      # Enforces at least one panel.
      # @api private
      def before_render
        raise ArgumentError, "MotionPrimitivesTransitionPanel requires at least one with_panel" unless panels?

        ensure_motion_options!
      end

      def call
        parts = [ viewport_tag ]
        parts.public_send(controls == :before ? :unshift : :push, controls_tag) if triggers?
        element_tag(:div, **root_attributes(root_markup)) { safe_join(parts) }
      end

      private

      def panel_entries = (@panel_entries ||= [])
      def trigger_entries = (@trigger_entries ||= [])

      def current_index = active_index.to_i.clamp(0, panel_entries.size - 1)

      def root_markup
        style = [ "#{VAR}-enter: #{enter_from}", "#{VAR}-exit: #{exit_to}", "#{VAR}-blur: #{blur}",
                  "#{VAR}-duration: #{duration_css}", "#{VAR}-easing: var(--motion-ease-#{easing})" ].join("; ")
        { "style" => style, "data-directional" => directional.to_s }
      end

      def duration_css
        token = Poetry::Motion::Options::DURATIONS.include?(duration.to_s.to_sym)
        token ? "var(--motion-duration-#{duration})" : "#{duration}ms"
      end

      def controls_tag
        element_tag(:div, **element_attributes(:controls, { "class" => css(:controls, class: controls_class) })) do
          safe_join(trigger_entries.map { |entry| trigger_tag(entry) })
        end
      end

      def trigger_tag(entry)
        attrs = entry[:attrs].transform_keys(&:to_s)
        own = { "type" => "button", "class" => css(:trigger, class: attrs.delete("class")),
                "data-to" => entry[:to].to_s }
        if entry[:to].is_a?(Integer)
          on = entry[:to] == current_index
          own.merge!("data-active" => on.to_s, "aria-pressed" => on.to_s, "aria-controls" => panel_id(entry[:to]))
        else
          last = panel_entries.size - 1
          own["disabled"] = entry[:to] == :next ? current_index >= last : current_index <= 0
          own["aria-controls"] = viewport_id
        end
        element_tag(:button, capture(&entry[:block]), **element_attributes(:trigger, attrs.merge(own)))
      end

      def viewport_tag
        attrs = { "class" => css(:viewport, class: viewport_class), "id" => viewport_id }
        element_tag(:div, **element_attributes(:viewport, attrs)) do
          safe_join(panel_entries.each_with_index.map { |entry, index| panel_tag(entry, index) })
        end
      end

      def panel_tag(entry, index)
        attrs = entry[:attrs].transform_keys(&:to_s)
        own = { "class" => css(:panel, class: attrs.delete("class")), "id" => panel_id(index),
                "data-index" => index.to_s, "hidden" => index != current_index }
        element_tag(:div, capture(&entry[:block]), **element_attributes(:panel, attrs.merge(own)))
      end

      def viewport_id = (@viewport_id ||= poetry_instance_id("motion-primitives-transition-panel"))
      def panel_id(index) = "#{viewport_id}-panel-#{index}"
    end
  end
end
