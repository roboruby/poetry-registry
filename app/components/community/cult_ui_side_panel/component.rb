# frozen_string_literal: true

module Community
  module CultUiSidePanel
    # A dark panel that opens in place, in the page's flow. At rest it is
    # a header row and nothing else: 160 px wide (260 px from the md
    # breakpoint) with a 44 px curve on its right. Opening takes its width
    # to 97% of its container in 0.3 s while its height follows the
    # content on a spring (0.65 s, bounce 0.02), and the content enters
    # after 0.3 s, rising 30 px from 0.9 scale. Closing fades the content
    # out and brings the width and height back. The block is the content,
    # shown only while the panel is open: closed, it is hidden and inert,
    # so nothing in it loads or takes focus.
    #
    # The header slot is the top row (the original's renderButton). Give
    # the panel an id: and a button with commandfor: that id and
    # command: "--toggle" (or "--open", "--close") moves it; the controller
    # keeps aria-expanded and aria-controls on every such button, so a
    # button shows "open" or "close" with group-aria-expanded classes.
    # open: true renders it open.
    #
    # Adapted from cult-ui's side-panel (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version takes panelOpen and handlePanelOpen and a renderButton
    # function; here they are open:, the command buttons and the header
    # slot.
    #
    # @example A panel a button opens
    #   <%= cult_ui_side_panel(id: "notes-panel") do |panel| %>
    #     <% panel.with_header do %>
    #       <%= poetry_button(command: "--toggle", commandfor: "notes-panel", variant: :secondary) { "Notes" } %>
    #     <% end %>
    #     <p class="p-4">The panel's content.</p>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_side_panel

      CONTROLLER = :"community--cult-ui-side-panel"

      AGENT_RULES = [
        "Give it an id: and a button with commandfor: that id and command: \"--toggle\" (also \"--open\", " \
        "\"--close\") moves it; the controller keeps aria-expanded and aria-controls on those buttons.",
        "with_header is the top row, always shown. The block is the content, shown only while open."
      ].freeze

      renders_one :header, doc: "The top row, always shown: a title and the button that moves the panel."

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :open
            action :command, on: :command
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on(:content) { controller(CONTROLLER) { target :content } }
        on(:body) { controller(CONTROLLER) { target :body } }
      end

      option :open, :boolean, default: false, doc: "Renders the panel open."

      part "cult-ui-side-panel", "The root, the width of its container",
           states: { "data-open" => { condition: "always - open:, then the controller", values: %w[true false] } }
      part "cult-ui-side-panel-panel", "The dark panel: its width and curve"
      part "cult-ui-side-panel-header", "The top row, always shown"
      part "cult-ui-side-panel-content", "The row that grows to the content's height"
      part "cult-ui-side-panel-body", "The clipped content, hidden and inert while closed"
      part "cult-ui-side-panel-inner", "The content, which fades and rises in after the width is done"

      # The root: the state.
      def root_attributes
        super("data-open" => open.to_s)
      end

      private

      def base_id = @base_id ||= @html_attributes["id"].presence || poetry_instance_id("cult-ui-side-panel")

      def content_id = "#{base_id}-content"

      def content_attributes
        element_attributes(:content, { "id" => content_id })
      end

      def body_attributes
        element_attributes(:body, open ? {} : { "hidden" => true, "inert" => true })
      end
    end
  end
end
