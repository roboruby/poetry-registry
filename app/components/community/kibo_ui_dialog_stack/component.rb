# frozen_string_literal: true

module Community
  module KiboUiDialogStack
    # A stack of dialogs in one modal. A trigger opens it over a dimmed
    # window; only the active panel shows in full, centred and at most 32rem
    # wide. The panels before it stay behind it, each one step higher
    # (offset: pixels) and narrower by 10px, with their words hidden, and
    # the panels after it wait hidden. Next and Previous move to the next
    # and previous panel; with clickable: a panel behind can be clicked to
    # go back to it. Escape, a click on the dimmed window and the browser's
    # own close all close it, and focus returns to the trigger. The panels
    # keep their place across a close.
    #
    # Every change a person makes dispatches
    # community--kibo-ui-dialog-stack:change with { open, index }; a value
    # written by a script or a morph repaints and dispatches nothing.
    #
    # The modal is a native <dialog> opened with showModal(): the top
    # layer, the focus trap and Escape are the browser's, and the dialog is
    # named by the active panel's title. Focus lands on the active panel's
    # title when the stack opens and when a panel takes over.
    #
    # Adapted from Kibo UI's dialog-stack (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original's
    # DialogStack, trigger, overlay, body and content parts are one component
    # here: the trigger and each panel are slots, the overlay is the dialog's
    # backdrop, and a panel's header is its title: and description:.
    #
    # @example Three dialogs, the second and third taking a step back
    #   <%= kibo_ui_dialog_stack(clickable: true) do |stack| %>
    #     <% stack.with_trigger(variant: :outline) { "Show me" } %>
    #     <% stack.with_panel(title: "First", description: "Start here.") do %>
    #       <%= stack.next_button %>
    #     <% end %>
    #     <% stack.with_panel(title: "Second", description: "Keep going.") do %>
    #       <%= stack.previous_button %>
    #       <%= stack.next_button %>
    #     <% end %>
    #     <% stack.with_panel(title: "Third", description: "Done.") do %>
    #       <%= stack.previous_button %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_dialog_stack

      CONTROLLER = :"community--kibo-ui-dialog-stack"

      AGENT_RULES = [
        "with_trigger takes Button props and opens the stack; with_panel(title:, description:) is one dialog, " \
        "in order, and its block is the footer.",
        "In a panel's footer put stack.previous_button and stack.next_button (the first panel has no previous, " \
        "the last no next); both take the words as text and Button props as keywords.",
        "open: opens the stack when the page arrives, index: names the panel that shows, clickable: lets a click " \
        "on a panel behind go back to it, offset: is each step's height in pixels.",
        "Listen for community--kibo-ui-dialog-stack:change (detail { open, index }) to act on a person's move."
      ].freeze

      REQUIRED_SLOTS = { panel: "at least one panel" }.freeze
      SLOT_RENDERS = { trigger: Poetry::Ui::Button::Component }.freeze

      renders_one :trigger,
                  doc: "The control that opens the stack: a Button (keywords are Button props), wired for you.",
                  renders: lambda { |**options, &block|
                    Poetry::Ui::Button::Component.new(**options, **stimulus_attributes_for(:trigger), &block)
                  }

      renders_many :panels,
                   doc: "One dialog: title: (its heading and the dialog's name while it shows), description: " \
                        "(muted copy under it); the block is its footer.",
                   renders: lambda { |title:, description: nil, **attributes, &block|
                     panel_list << { title: title, description: description, attributes: attributes, footer: block }
                     nil
                   }

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :open
            value :index
            value :clickable
            value :offset
          end
        end
        on :trigger do
          controller(CONTROLLER) do
            target :trigger
            action :show, on: :click
          end
        end
        on :dialog do
          controller CONTROLLER do
            target :dialog
            action :cancel, on: :cancel
            action :closed, on: :close
            action :backdrop, on: :click
          end
        end
        on :panel do
          controller CONTROLLER do
            target :panel
            action :pick, on: :click
          end
        end
        on :next do
          controller(CONTROLLER) { action :next, on: :click }
        end
        on :previous do
          controller(CONTROLLER) { action :previous, on: :click }
        end
      end

      option :open, :boolean, default: false,
                              doc: "Opens the stack when the page arrives, and follows a render that changes it."
      option :index, :integer, default: 0, doc: "The panel that shows in full, counting from 0."
      option :clickable, :boolean, default: false, doc: "A click on a panel behind the active one goes back to it."
      option :offset, :integer, default: 10, doc: "How far each panel behind sits above the one in front, in pixels."

      validates :index, numericality: { greater_than_or_equal_to: 0 }
      validates :offset, numericality: { greater_than_or_equal_to: 0 }

      part "kibo-ui-dialog-stack", "The root around the trigger and the dialog",
           states: { "data-clickable" => "set when a panel behind can be clicked to go back to it" }
      part "kibo-ui-dialog-stack-dialog", "The native <dialog>: the window-wide surface whose backdrop dims the page"
      part "kibo-ui-dialog-stack-body", "The centred column the panels sit in, at most 32rem wide"
      part "kibo-ui-dialog-stack-panel", "One dialog's card",
           states: { "data-position" => { condition: "always - where the panel is against the active one",
                                          values: %w[before active after] } }
      part "kibo-ui-dialog-stack-panel-body", "A panel's words and footer; inert and clear while it is not active"
      part "kibo-ui-dialog-stack-header", "A panel's title and description"
      part "kibo-ui-dialog-stack-title", "A panel's heading"
      part "kibo-ui-dialog-stack-description", "A panel's muted copy"
      part "kibo-ui-dialog-stack-footer", "A panel's action row"

      # Raises unless there is a panel.
      def before_render
        raise ArgumentError, "KiboUiDialogStack requires a with_panel" if panels.empty?
      end

      # The root: the clickable state beside the core attributes.
      def root_attributes
        own = {}
        own["data-clickable"] = "" if clickable
        super(own)
      end

      # A Next button for a panel's footer: it moves to the next panel and
      # is disabled on the last. text: and Button props (variant:, size:)
      # shape it.
      def next_button(text = nil, **options, &block)
        nav_button(:next, text || t("community.kibo_ui_dialog_stack.next", default: "Next"), options, block) do |last|
          last
        end
      end

      # A Previous button for a panel's footer: it moves to the previous
      # panel and is disabled on the first.
      def previous_button(text = nil, **options, &block)
        nav_button(:previous, text || t("community.kibo_ui_dialog_stack.previous", default: "Previous"),
                   options, block) { |_last| @rendering_index.to_i.zero? }
      end

      private

      def panel_list = @panel_list ||= []

      # The panel's footer: its block, called with the panel's place known
      # so the buttons inside it know the ends.
      def footer_for(panel, position)
        @rendering_index = position
        panel[:footer] ? helpers.capture(&panel[:footer]) : nil
      ensure
        @rendering_index = nil
      end

      def nav_button(name, text, options, block)
        last = @rendering_index.to_i >= panel_list.size - 1
        disabled = yield(last)
        options = { variant: :outline }.merge(options)
        options[:disabled] = true if disabled
        options[:class] = classnames(css(:"#{name}_button"), options[:class])
        render(Poetry::Ui::Button::Component.new(**options, **stimulus_attributes_for(name))) do
          block ? helpers.capture(&block) : text
        end
      end

      def active_index = index.clamp(0, [ panel_list.size - 1, 0 ].max)

      def position_of(position)
        return "active" if position == active_index

        position < active_index ? "before" : "after"
      end

      def dialog_attributes
        own = { "aria-labelledby" => title_id(active_index), "aria-modal" => "true" }
        element_attributes(:dialog, own)
      end

      def panel_attributes(position, attributes)
        own = { "data-position" => position_of(position), "data-index" => position }
        own["class"] = classnames(css(:panel), attributes[:class])
        element_attributes(:panel, attributes.except(:class).merge(own))
      end

      def body_attributes(position)
        own = {}
        own["inert"] = true unless position == active_index
        element_attributes(:panel_body, own)
      end

      def title_id(position) = "#{instance_id}-title-#{position}"

      def instance_id = @instance_id ||= poetry_instance_id("kibo-ui-dialog-stack")
    end
  end
end
