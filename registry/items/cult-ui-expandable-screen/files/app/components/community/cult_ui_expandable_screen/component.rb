# frozen_string_literal: true

module Community
  module CultUiExpandableScreen
    # A trigger that opens into a full-screen panel. The panel grows out of
    # the trigger's box, its corners easing from the trigger's to its own,
    # and shrinks back into it when it closes. The panel is a native modal
    # <dialog>, so focus moves into it and stays there, Escape closes it and
    # it sits above everything; the page behind stops scrolling while it is
    # open. The server renders the collapsed trigger (or, with
    # default_expanded: true, the open panel) and the controller runs the
    # morph through poetry-motion; reduced motion opens and closes at once.
    #
    # Adapted from cult-ui's expandable-screen (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version is a context provider with Trigger, Content and Background
    # parts that share a motion layoutId; here the root is the provider and
    # the morph's source, with_trigger is the trigger, the content block is
    # the panel, and onExpandChange becomes the expand and collapse events.
    #
    # @example A call to action that opens a contact form
    #   <%= cult_ui_expandable_screen(label: "Contact sales") do |screen| %>
    #     <% screen.with_trigger(size: :lg) { "Contact sales" } %>
    #     <%= render "sales/contact_form" %>
    #   <% end %>
    class Component < Poetry::Core::Component
      include Poetry::Ui::ComposableTrigger

      helper :cult_ui_expandable_screen

      CONTROLLER = :"community--cult-ui-expandable-screen"
      LENGTH = /\A(0|\d+(\.\d+)?(px|rem|em|%))\z/

      AGENT_RULES = [
        Poetry::Ui::ComposableTrigger::AGENT_RULE,
        "label: is the expanded screen's accessible name; with_trigger takes Button props and opens it.",
        "The content block is the whole screen: lay it out to fill the panel and scroll, and leave the top right " \
        "corner to the close button.",
        "Close it from inside with Escape, the close button, a form with method=\"dialog\", or any control wired to " \
        "community--cult-ui-expandable-screen#collapse."
      ].freeze

      REQUIRED_SLOTS = { trigger: "the control that expands the screen" }.freeze
      SLOT_RENDERS = { trigger: Poetry::Ui::Button::Component }.freeze

      renders_one :trigger,
                  doc: "The control that expands the screen - a composed Button (keywords are Button props), wired " \
                       "for you (aria-expanded, aria-controls); compose: true yields the wiring for your own control.",
                  renders: lambda { |**options, &block|
                    wiring = {
                      "aria-haspopup" => "dialog", "aria-expanded" => default_expanded.to_s, "aria-controls" => content_id
                    }.merge(stimulus_attributes_for(:control))
                    composed_trigger(wiring, options, &block) ||
                      Poetry::Ui::Button::Component.new(**wiring, **options, &block)
                  }

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :duration, from: :duration_ms
            value :lock_scroll
          end
        end
        on :trigger do
          controller(CONTROLLER) { target :trigger }
        end
        on :control do
          controller CONTROLLER do
            target :control
            action :expand, on: :click
          end
        end
        on :content do
          controller CONTROLLER do
            target :content
            action :collapse, on: :cancel
            action :closed, on: :close
            action :submitted, on: :submit
          end
        end
        on :panel do
          controller(CONTROLLER) { target :panel }
        end
        on :close do
          controller(CONTROLLER) { action :collapse, on: :click }
        end
      end

      option :label, :string, required: true, doc: "The expanded screen's accessible name, announced when it opens."
      option :default_expanded, :boolean, default: false, doc: "Renders the screen already expanded."
      option :trigger_radius, :string,
             doc: "The corner the panel grows from and shrinks back to, a CSS length; the trigger's own corner when blank."
      option :content_radius, :string, default: "24px", doc: "The expanded panel's corner radius, a CSS length."
      option :animation_duration, :float, default: 0.3, doc: "Seconds the panel takes to grow to full screen."
      option :lock_scroll, :boolean, default: true, doc: "Stops the page behind from scrolling while it is expanded."
      option :show_close_button, :boolean, default: true, doc: "Renders the round close button in the panel's corner."
      option :content_class, :string, doc: "Classes merged onto the panel; bg-primary text-primary-foreground by default."
      option :close_button_class, :string, doc: "Classes merged onto the close button, which takes the panel's text color."

      validates :trigger_radius, :content_radius, format: { with: LENGTH }, allow_blank: true
      validates :animation_duration, numericality: { greater_than_or_equal_to: 0 }

      requires_content "the expanded screen"

      part "cult-ui-expandable-screen", "The root around the trigger: the box the panel grows from (the original's " \
                                        "transparent background layer), with trigger_radius as its corner",
           states: { "data-open" => "expanded", "data-closed" => "collapsed" }
      part "cult-ui-expandable-screen-trigger", "Holds the trigger; fades and shrinks away while the screen is " \
                                                "expanded and comes back after the panel starts to close",
           states: { "data-open" => "expanded", "data-closed" => "collapsed" }
      part "cult-ui-expandable-screen-content", "The modal <dialog> that holds the panel, a viewport-filling frame " \
                                                "with no backdrop",
           states: { "data-open" => "expanded", "data-closed" => "collapsed or shrinking back" }
      part "cult-ui-expandable-screen-panel", "The full-screen panel the morph clips: content_class colors it, " \
                                              "content_radius rounds it, and it scrolls"
      part "cult-ui-expandable-screen-body", "The content block, faded in after the panel starts to grow"
      part "cult-ui-expandable-screen-close", "The round close button in the panel's top right corner"

      def before_render
        raise ArgumentError, "CultUiExpandableScreen requires with_trigger (the control that expands it)" unless trigger?

        ensure_content!
      end

      # The root, with the screen's state and the corner the panel grows from.
      def root_attributes
        attributes = super({ "data-#{state}" => "" })
        corner = "border-radius: #{trigger_radius}" if trigger_radius.present?
        attributes["style"] = [ corner, attributes["style"] ].compact_blank.join("; ").presence
        attributes.compact
      end

      private

      def state = default_expanded ? "open" : "closed"
      def duration_ms = (animation_duration * 1000).round

      def content_id
        @content_id ||= "#{poetry_instance_id("cult-ui-expandable-screen")}-content"
      end

      def trigger_attributes = element_attributes(:trigger, { "data-#{state}" => "" })

      def content_attributes
        attributes = { "id" => content_id, "aria-label" => label, "data-#{state}" => "" }
        attributes["open"] = true if default_expanded
        element_attributes(:content, attributes)
      end

      def panel_attributes
        attributes = { "class" => css(:panel, class: content_class), "tabindex" => "-1", "autofocus" => true }
        attributes["style"] = "border-radius: #{content_radius}" if content_radius.present?
        element_attributes(:panel, attributes)
      end

      def close_attributes
        element_attributes(:close, { "type" => "button", "class" => css(:close, class: close_button_class),
                                     "aria-label" => t("community.cult_ui_expandable_screen.close", default: "Close") })
      end
    end
  end
end
