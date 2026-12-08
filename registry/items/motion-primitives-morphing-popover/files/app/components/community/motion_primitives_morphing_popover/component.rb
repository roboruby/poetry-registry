# frozen_string_literal: true

module Community
  module MotionPrimitivesMorphingPopover
    # A trigger that morphs into its popover: pressing it, the panel grows
    # out of the trigger's box to its own, centred over the trigger, and on
    # Escape, a press outside or a close control it shrinks back into the
    # trigger. A piece the trigger and the panel both mark with the same
    # shared name (shared(:label): the trigger's words and the panel's
    # placeholder) travels from its place on one side to its place on the
    # other as the panel grows or shrinks. The server renders the closed
    # trigger (or, with open: true, the open panel); the controller runs
    # the morph through poetry-motion, and reduced motion opens and closes
    # at once.
    #
    # Adapted from motion-primitives/morphing-popover (MIT, Copyright (c)
    # 2024 ibelick), https://github.com/ibelick/motion-primitives. The React
    # version is a context provider with Trigger and Content parts sharing
    # a motion layoutId; here the root is the provider, with_trigger is the
    # trigger, the content block is the panel, a piece the two share (the
    # demo's label) is shared(name), and onOpenChange becomes the open and close
    # events.
    #
    # @example A note that opens from an "Add Note" button
    #   <%= motion_primitives_morphing_popover(content_class: "w-80 p-0") do |popover| %>
    #     <% popover.with_trigger(variant: :outline) { "Add Note" } %>
    #     <%= render "notes/form" %>
    #   <% end %>
    class Component < Poetry::Core::Component
      include Poetry::Ui::ComposableTrigger

      helper :motion_primitives_morphing_popover

      CONTROLLER = :"community--motion-primitives-morphing-popover"
      SHARED = /\A[a-z][a-z0-9_]*\z/

      AGENT_RULES = [
        Poetry::Ui::ComposableTrigger::AGENT_RULE,
        "with_trigger takes Button props and opens the popover; the content block is the panel, centred over the trigger.",
        "Size the panel with content_class: (w-80 h-48 p-0 ...); close it from inside with any control wired to " \
        "community--motion-primitives-morphing-popover#close.",
        "Splat **popover.shared(:label) on a piece of the trigger and on one of the panel (a placeholder): " \
        "it travels from one to the other as the panel opens and closes."
      ].freeze

      REQUIRED_SLOTS = { trigger: "the control that opens the popover" }.freeze
      SLOT_RENDERS = { trigger: Poetry::Ui::Button::Component }.freeze

      renders_one :trigger,
                  doc: "The control that opens the popover - a composed Button (keywords are Button props), wired " \
                       "for you (aria-expanded, aria-controls); compose: true yields the wiring for your own control.",
                  renders: lambda { |**options, &block|
                    wiring = {
                      "id" => "#{instance_id}-trigger", "aria-haspopup" => "dialog",
                      "aria-expanded" => open.to_s, "aria-controls" => content_id
                    }.merge(stimulus_attributes_for(:control))
                    composed_trigger(wiring, options, &block) ||
                      Poetry::Ui::Button::Component.new(**wiring, **options, &block)
                  }

      use_stimulus do
        on :root do
          controller(CONTROLLER) { register }
        end
        on :trigger do
          controller(CONTROLLER) { target :trigger }
        end
        on :control do
          controller CONTROLLER do
            target :control
            action :open, on: :click
          end
        end
        on :content do
          controller(CONTROLLER) { target :content }
        end
      end

      option :open, :boolean, default: false, doc: "Renders the popover already open (the original's defaultOpen)."
      option :label, :string, doc: "The panel's accessible name; the trigger's text names it when blank."
      option :content_class, :string,
             doc: "Classes merged onto the panel, such as its size (w-80 h-48) or p-0 for content that pads itself."

      requires_content "the popover's panel"

      part "motion-primitives-morphing-popover", "The root: centres the panel over the trigger",
           states: { "data-open" => "open", "data-closed" => "closed" }
      part "motion-primitives-morphing-popover-trigger", "Holds the trigger; hidden while the panel covers it",
           states: { "data-open" => "open or shrinking back", "data-closed" => "closed" }
      part "motion-primitives-morphing-popover-content", "The panel (role=dialog) that grows out of the trigger",
           states: { "data-open" => "open or shrinking back", "data-closed" => "closed" }
      part "motion-primitives-morphing-popover-label", "shared(:label): a piece of the trigger and one of the " \
                                                       "panel that travels between them"

      def before_render
        raise ArgumentError, "MotionPrimitivesMorphingPopover requires with_trigger" unless trigger?

        ensure_content!
      end

      def root_attributes = super({ "data-#{state}" => "" })

      # The attributes that mark an element as a shared piece: the same name
      # on a piece of the trigger and one of the panel travels between them.
      #
      # @param name [Symbol, String] :label or a name of your own
      # @return [Hash] attributes to splat onto the element
      def shared(name)
        unless name.to_s.match?(SHARED) && !%w[trigger content].include?(name.to_s)
          raise ArgumentError, "shared(#{name.inspect}) takes a lowercase name like :label"
        end

        { "data-slot" => "#{root_slot}-#{name.to_s.tr("_", "-")}", "data-#{CONTROLLER}-target" => "shared" }
      end

      private

      def state = open ? "open" : "closed"
      def instance_id = @instance_id ||= poetry_instance_id("motion-primitives-morphing-popover")
      def content_id = "#{instance_id}-content"

      def trigger_attributes = element_attributes(:trigger, { "data-#{state}" => "" })

      def content_attributes
        attributes = { "id" => content_id, "role" => "dialog", "class" => css(:content, class: content_class),
                       "data-#{state}" => "" }
        if label.present? then attributes["aria-label"] = label
        else attributes["aria-labelledby"] = "#{instance_id}-trigger"
        end
        attributes["hidden"] = true unless open
        element_attributes(:content, attributes)
      end
    end
  end
end
