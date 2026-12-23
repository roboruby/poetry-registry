# frozen_string_literal: true

module Community
  module MotionPrimitivesMorphingDialog
    # A card that morphs into a dialog. The trigger (any markup, usually an
    # image, a title and a subtitle) grows into the centered panel, and the
    # pieces both sides mark with the same shared name (shared(:image),
    # shared(:title), shared(:subtitle)) travel from their place in the card
    # to their place in the panel; closing runs it back. The panel is a native
    # modal <dialog> over a blurred backdrop, so focus moves in and stays,
    # Escape, a press outside the panel and the corner X close it, focus
    # returns to the trigger, and the page behind stops scrolling. The server
    # renders the closed card; the controller runs the morph as a view
    # transition through poetry-motion, and reduced motion opens and closes
    # at once.
    #
    # Adapted from motion-primitives/morphing-dialog (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives. The React
    # version is a context provider with Trigger, Container, Content, Image,
    # Title, Subtitle, Description and Close parts tied by motion layoutIds;
    # here with_trigger is the trigger, the content block is the panel, the
    # Container is the <dialog>, and shared(name) stands in for a layoutId.
    #
    # @example A product card that opens into its details
    #   <%= motion_primitives_morphing_dialog(label: "EB27") do |dialog| %>
    #     <% dialog.with_trigger do %>
    #       <%= image_tag "lamp.jpg", alt: "", **dialog.shared(:image) %>
    #       <%= tag.div "EB27", **dialog.shared(:title) %>
    #     <% end %>
    #     <%= image_tag "lamp.jpg", alt: "", **dialog.shared(:image) %>
    #     <%= tag.div "EB27", **dialog.shared(:title) %>
    #     <%= tag.div(**dialog.shared(:description)) do %>...<% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      include Poetry::Motion::Options

      helper :motion_primitives_morphing_dialog

      CONTROLLER = :"community--motion-primitives-morphing-dialog"
      SHARED = /\A[a-z][a-z0-9_]*\z/

      AGENT_RULES = [
        "label: is the dialog's accessible name; with_trigger is the card that opens it (a <button>: keep " \
        "interactive controls out of it).",
        "Mark the pieces that travel with **dialog.shared(:image), (:title), (:subtitle): the same name in the " \
        "trigger and the panel morphs one into the other. shared(:description) fades and rises in with the panel and leaves the same way.",
        "The content block is the panel; leave its top right corner to the close button."
      ].freeze

      REQUIRED_SLOTS = { trigger: "the card that opens the dialog" }.freeze

      renders_one :trigger,
                  doc: "The card that opens the dialog: a <button> holding the block, wired for you (aria-haspopup, " \
                       "aria-expanded, aria-controls). class: merges onto the card frame, style: is passed through.",
                  renders: lambda { |**options, &block|
                    element_tag(:button, **trigger_attributes(options), &block)
                  }

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :duration, from: :duration_ms
            value :spring, from: :spring_value, if: -> { spring.present? }
          end
        end
        on :trigger do
          controller CONTROLLER do
            target :trigger
            action :open, on: :click
          end
        end
        on :content do
          controller CONTROLLER do
            target :content
            action :dismiss, on: :cancel
            action :outside, on: :pointerdown
            action :closed, on: :close
          end
        end
        on :panel do
          controller(CONTROLLER) { target :panel }
        end
        on :close do
          controller(CONTROLLER) { action :close, on: :click }
        end
      end

      option :label, :string, required: true, doc: "The dialog's accessible name, announced when it opens."
      motion_options spring: nil, animate: false
      option :duration, :float, default: 0.25, doc: "Seconds the morph takes, each way; with spring:, the backdrop's fade."
      option :content_class, :string, doc: "Classes merged onto the panel (a bordered card 500 px wide from sm by default)."
      option :show_close_button, :boolean, default: true, doc: "Renders the X in the panel's top right corner."
      option :close_button_class, :string, doc: "Classes merged onto the close button (for a light X over an image, say)."

      validates :duration, numericality: { greater_than_or_equal_to: 0 }

      requires_content "the dialog panel"

      part "motion-primitives-morphing-dialog", "The root: no box of its own, it holds the trigger and the dialog",
           states: { "data-open" => "the dialog is open", "data-closed" => "the dialog is closed" }
      part "motion-primitives-morphing-dialog-trigger", "The card <button> the panel grows out of; hidden in place " \
                                                        "while the dialog is open",
           states: { "data-open" => "the dialog is open", "data-closed" => "the dialog is closed" }
      part "motion-primitives-morphing-dialog-content", "The modal <dialog>, a viewport-filling frame that centers " \
                                                        "the panel over a blurred backdrop",
           states: { "data-open" => "open", "data-closed" => "closed" }
      part "motion-primitives-morphing-dialog-panel", "The panel the trigger morphs into; content_class styles it"
      part "motion-primitives-morphing-dialog-close", "The X in the panel's top right corner"
      part "motion-primitives-morphing-dialog-image", "shared(:image): an image that travels between card and panel"
      part "motion-primitives-morphing-dialog-title", "shared(:title): the title that travels between card and panel"
      part "motion-primitives-morphing-dialog-subtitle", "shared(:subtitle): the subtitle that travels between " \
                                                         "card and panel"
      part "motion-primitives-morphing-dialog-description", "shared(:description): panel text that fades and rises " \
                                                            "in as the panel opens and back out as it closes"

      def before_render
        raise ArgumentError, "MotionPrimitivesMorphingDialog requires with_trigger (the card that opens it)" unless trigger?

        ensure_content!
        ensure_motion_options!
      end

      def root_attributes = super({ "data-closed" => "" })

      # The attributes that mark an element as a shared piece: the same name
      # in the trigger and the panel morphs one into the other.
      #
      # @param name [Symbol, String] :image, :title, :subtitle, :description or a name of your own
      # @return [Hash] attributes to splat onto the element
      def shared(name)
        raise ArgumentError, "shared(#{name.inspect}) takes a lowercase name like :image" unless name.to_s.match?(SHARED)

        { "data-slot" => "#{root_slot}-#{name.to_s.tr("_", "-")}" }
      end

      private

      def duration_ms = (duration * 1000).round

      def instance_id
        @instance_id ||= poetry_instance_id("motion-primitives-morphing-dialog")
      end

      def content_id = "#{instance_id}-content"

      def trigger_attributes(options)
        options = options.transform_keys(&:to_s)
        attributes = {
          "type" => "button", "id" => "#{instance_id}-trigger", "class" => css(:trigger, class: options.delete("class")),
          "aria-haspopup" => "dialog", "aria-expanded" => "false", "aria-controls" => content_id, "data-closed" => ""
        }
        element_attributes(:trigger, options.merge(attributes))
      end

      def content_attributes
        element_attributes(:content, { "id" => content_id, "aria-label" => label, "data-closed" => "" })
      end

      def panel_attributes
        element_attributes(:panel, { "id" => "#{instance_id}-panel", "class" => css(:panel, class: content_class) })
      end

      def close_attributes
        element_attributes(:close, {
                             "type" => "button", "class" => css(:close, class: close_button_class),
                             "aria-label" => t("community.motion_primitives_morphing_dialog.close", default: "Close dialog")
                           })
      end
    end
  end
end
