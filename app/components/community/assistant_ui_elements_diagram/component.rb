# frozen_string_literal: true

module Community
  module AssistantUiElementsDiagram
    # A titled paper frame around any diagram (an svg, an image, a rendered
    # mermaid chart): the title, the zoom as a percentage and four controls
    # (zoom out, zoom in, reset, open full screen) over a viewport whose
    # canvas is scaled. The zoom is browser state: the controller applies
    # each step at once (0.25 between 0.25 and 4, the port's choice; the
    # original leaves the step to the host), reset returns to the server's
    # zoom, and a zoom event carries the new value for a host to keep.
    #
    # Adapted from assistant-ui's elements-diagram (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A diagram with a full-screen page
    #   <%= assistant_ui_elements_diagram(title: "Request flow", expand_url: diagram_path(d)) { raw d.svg } %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_diagram


      AGENT_RULES = [
        "The block is the diagram. zoom: is the starting scale; the zoom buttons change it in the browser, reset returns to it.",
        "expand_url: makes the maximize control a link; without it the control is disabled. A URL that is not http, https, mailto or relative is dropped."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-diagram" do
            register
            value :zoom
          end
        end
        on :canvas do
          controller(:"community--assistant-ui-elements-diagram") { target :canvas }
        end
        on :zoom_label do
          controller(:"community--assistant-ui-elements-diagram") { target :label }
        end
        on :zoom_out do
          controller :"community--assistant-ui-elements-diagram" do
            action :zoom_out, on: :click
          end
        end
        on :zoom_in do
          controller :"community--assistant-ui-elements-diagram" do
            action :zoom_in, on: :click
          end
        end
        on :reset do
          controller :"community--assistant-ui-elements-diagram" do
            action :reset, on: :click
          end
        end
      end

      option :title, :string, required: true, doc: "The name shown in the header; long ones truncate."
      option :zoom, :float, default: 1.0, doc: "The starting scale, 1 being 100%."
      option :expand_url, :string, doc: "Where the full-screen control goes; without it the control is disabled."

      part "assistant-ui-elements-diagram", "The root"
      part "assistant-ui-elements-diagram-title", "The title"
      part "assistant-ui-elements-diagram-zoom", "The zoom percentage"
      part "assistant-ui-elements-diagram-zoom-out", "The zoom out button"
      part "assistant-ui-elements-diagram-zoom-in", "The zoom in button"
      part "assistant-ui-elements-diagram-reset", "The reset button"
      part "assistant-ui-elements-diagram-expand", "The full-screen link or disabled button"
      part "assistant-ui-elements-diagram-viewport", "The clipping viewport"
      part "assistant-ui-elements-diagram-canvas", "The scaled canvas holding the diagram"

      private

      def percent = "#{(zoom.to_f * 100).round}%"
      def scale = zoom.to_f.round(4).then { |v| v == v.to_i ? v.to_i : v }
      def href = Community::AssistantUiElementsHrefHelper.safe_href(expand_url)
    end
  end
end
