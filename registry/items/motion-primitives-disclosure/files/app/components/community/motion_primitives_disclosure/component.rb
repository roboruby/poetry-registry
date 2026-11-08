# frozen_string_literal: true

module Community
  module MotionPrimitivesDisclosure
    # A disclosure whose panel grows open and fades in, and shrinks shut
    # and fades out. The trigger is your own markup (a line of text, a
    # card's header) made into a button that toggles the panel, mirrors
    # aria-expanded and answers Enter and Space. The server renders the
    # open or closed state; the panel is a Poetry Collapsible, so the
    # toggle, the measured height and the exit timing are its own. Reduced
    # motion opens and closes at once.
    #
    # Adapted from motion-primitives/disclosure (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives. The React
    # version is a context provider with Trigger and Content parts on a
    # motion AnimatePresence; here the root is the provider, with_trigger
    # is the trigger, the content block is the panel, the expanded and
    # collapsed variants become data-starting-style / data-ending-style
    # classes on content_class:, and onOpenChange is the Collapsible's
    # own state on the root (data-open / data-closed).
    #
    # @example A "Show more" line over a code sample
    #   <%= motion_primitives_disclosure(class: "w-full rounded-md border px-3") do |disclosure| %>
    #     <% disclosure.with_trigger(class: "w-full py-2 text-left text-sm") { "Show more" } %>
    #     <p class="pb-3 text-sm">The rest of the story.</p>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_disclosure

      AGENT_RULES = [
        "with_trigger { ... } takes your trigger's content (text or markup) and class:; it renders as a full-reset " \
        "button wired to toggle the panel.",
        "The content block is the panel; pad it inside (pb-3), never with margins on the panel itself.",
        "open: server-renders the panel open. Extra entry/exit effects go on content_class: as " \
        "data-starting-style:/data-ending-style: classes (with the property added to the transition)."
      ].freeze

      REQUIRED_SLOTS = { trigger: "the control that opens and closes the panel" }.freeze

      renders_one :trigger,
                  doc: "The trigger's content - text or markup - rendered inside a button wired to toggle the " \
                       "panel; class: styles that button.",
                  renders: lambda { |**options, &block|
                    @trigger_class = options[:class]
                    block ? capture(&block) : ""
                  }

      option :open, :boolean, default: false, doc: "Server-renders the panel open; the trigger toggles it."
      option :content_class, :string,
             doc: "Classes for the panel, merged over the height and opacity animation - e.g. " \
                  "data-starting-style:translate-y-2 for a slide, or duration-200 for a faster transition."

      part "motion-primitives-disclosure", "The root - a Poetry Collapsible",
           states: { "data-open" => "the panel is open", "data-closed" => "the panel is closed" }
      part "motion-primitives-disclosure-trigger", "The button around the trigger's content - mirrors aria-expanded"
      # The panel keeps the Collapsible's own data-slot, collapsible-content
      # (data-starting-style / data-ending-style while it opens and closes).

      requires_content "the disclosed panel body"

      def before_render
        raise ArgumentError, "MotionPrimitivesDisclosure requires with_trigger" unless trigger?

        ensure_content!
      end

      private

      def collapsible
        Poetry::Ui::Collapsible::Component.new(open:, content_class: css(:content, class: content_class),
                                               **root_attributes.except("data-component"))
      end

      # The composed wiring arrives with its data nested; its slot name
      # becomes this item's.
      def trigger_attributes(wiring)
        wiring.merge(type: "button", class: css(:trigger, class: @trigger_class),
                     data: wiring.fetch(:data, {}).merge(slot: "motion-primitives-disclosure-trigger"))
      end
    end
  end
end
