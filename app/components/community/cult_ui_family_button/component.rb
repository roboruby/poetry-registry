# frozen_string_literal: true

module Community
  module CultUiFamilyButton
    # A small dark square button that springs open into a panel holding the
    # block's content. One real button, bottom centre, is a plus while the
    # panel is closed and an X while it is open; a press flips it, the box
    # springs from 4rem square to 200 by 250 and the content fades in after
    # 0.3 s. The box sits in four nested borders with the original's colours
    # in both schemes. Reduced motion changes it at once.
    #
    # Adapted from cult-ui's family-button (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version holds the state and mounts the children while expanded; here
    # the server renders the state it is given, the controller flips
    # data-state and aria-expanded, and the content is hidden while closed.
    #
    # @example A button that opens a list
    #   <%= cult_ui_family_button(open_label: "Open menu", close_label: "Close menu") do %>
    #     <p class="pt-6 text-center text-sm text-white">Hello</p>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_family_button

      CONTROLLER = :"community--cult-ui-family-button"

      AGENT_RULES = [
        "The block is what the open button shows; keep it within 196 by 190 px, its bottom is where the toggle sits.",
        "open_label: and close_label: name the toggle while closed and open; they come from the host's locale by default.",
        "Position the button yourself (absolute right-4 bottom-4 in a relative frame); it grows from where it is."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :expanded
            value :open_label, from: :open_name
            value :close_label, from: :close_name
          end
        end
        on :toggle do
          controller CONTROLLER do
            target :toggle
            action :toggle, on: :click
          end
        end
        on :content do
          controller(CONTROLLER) { target :content }
        end
      end

      option :expanded, :boolean, default: false, doc: "Renders the panel open."
      option :open_label, :string, doc: "The toggle's name while the panel is closed; \"Open\" when blank."
      option :close_label, :string, doc: "The toggle's name while the panel is open; \"Close\" when blank."

      requires_content "what the opened panel shows"

      part "cult-ui-family-button", "The root: it takes the button's place in the page",
           states: { "data-state" => { condition: "always", values: %w[collapsed expanded] } }
      part "cult-ui-family-button-frame", "The outer border: the box's width springs here",
           states: { "data-state" => { condition: "always", values: %w[collapsed expanded] } }
      part "cult-ui-family-button-ring", "The second nested border"
      part "cult-ui-family-button-ring-inner", "The third nested border"
      part "cult-ui-family-button-inner", "The fourth border, round the box"
      part "cult-ui-family-button-box", "The box whose height springs between 4rem and 250 px",
           states: { "data-state" => { condition: "always", values: %w[collapsed expanded] } }
      part "cult-ui-family-button-content", "The block's content: hidden while closed, fading in after the box has opened"
      part "cult-ui-family-button-toggle", "The real button: aria-expanded, named by open_label: and close_label:"
      part "cult-ui-family-button-plus", "The plus in its rounded square, shown while closed"
      part "cult-ui-family-button-close", "The X in its round chip, shown while open"

      # Needs content.
      # @api private
      def before_render
        ensure_content!
      end

      # The root: the state the stylesheet reads.
      def root_attributes
        super("data-state" => state)
      end

      # The toggle: a real button, named for what a press does.
      # @api private
      def toggle_attributes
        element_attributes(:toggle, { "type" => "button", "aria-expanded" => expanded.to_s,
                                      "aria-controls" => content_id, "aria-label" => expanded ? close_name : open_name })
      end

      # The content's attributes, with the id the toggle controls.
      # @api private
      def content_attributes
        element_attributes(:content, { "id" => content_id })
      end

      # @api private
      def state = expanded ? "expanded" : "collapsed"

      private

      def open_name = open_label.presence || t("community.cult_ui_family_button.open", default: "Open")
      def close_name = close_label.presence || t("community.cult_ui_family_button.close", default: "Close")
      def content_id = @content_id ||= "#{poetry_instance_id("cult-ui-family-button")}-content"
    end
  end
end
