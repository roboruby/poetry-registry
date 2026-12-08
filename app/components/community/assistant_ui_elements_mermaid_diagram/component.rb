# frozen_string_literal: true

module Community
  module AssistantUiElementsMermaidDiagram
    # A Mermaid diagram drawn from its source: the server renders the source
    # in a muted panel, and the Stimulus controller
    # community--assistant-ui-elements-mermaid-diagram loads beautiful-mermaid
    # in the browser, draws the SVG in the theme's colours and swaps it in.
    # A maximize button opens the diagram full screen, where it pans by drag
    # and zooms by wheel or the toolbar. Source that does not parse, a
    # flowchart cut off mid-edge, or a library that will not load leaves the
    # source showing with "diagram could not be rendered". While the
    # message is still streaming, streaming: true shows a skeleton. The
    # skeleton also stands in while the first draw waits on the library (a
    # modulepreload link starts fetching it with the page), so the first
    # paint is not the source; the source shows when the diagram cannot be
    # drawn, and in a browser without scripts.
    #
    # Adapted from assistant-ui's elements-mermaid-diagram (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A diagram in an assistant's answer
    #   <%= assistant_ui_elements_mermaid_diagram(code: part[:text]) %>
    # @example While the code block is still arriving
    #   <%= assistant_ui_elements_mermaid_diagram(code: partial, streaming: true) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_mermaid_diagram

      LIBRARY = "https://cdn.jsdelivr.net/npm/beautiful-mermaid@1.1.3/+esm"

      AGENT_RULES = [
        "code: is Mermaid source (flowchart, sequenceDiagram, stateDiagram-v2, classDiagram, erDiagram, ...), without the ``` fence.",
        "Pass streaming: true while the fenced block is still arriving; flip it to false (a Turbo morph or replace) once the block closes.",
        "library: is where beautiful-mermaid's ES module is imported from: jsDelivr by default, or a bare specifier the host's importmap pins."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-mermaid-diagram" do
            register
            value :code
            value :streaming
            value :library
          end
        end
        on :fallback do
          controller :"community--assistant-ui-elements-mermaid-diagram" do
            target :fallback
          end
        end
        on :message do
          controller :"community--assistant-ui-elements-mermaid-diagram" do
            target :message
          end
        end
        on :diagram do
          controller :"community--assistant-ui-elements-mermaid-diagram" do
            target :diagram
          end
        end
        on :trigger do
          controller :"community--assistant-ui-elements-mermaid-diagram" do
            target :trigger
            action :open, on: :click
          end
        end
        on :overlay do
          controller :"community--assistant-ui-elements-mermaid-diagram" do
            target :overlay
            action :cancel, on: :cancel
          end
        end
        on :viewport do
          controller :"community--assistant-ui-elements-mermaid-diagram" do
            target :viewport
          end
        end
        on :zoom_content do
          controller :"community--assistant-ui-elements-mermaid-diagram" do
            target :zoom_content
          end
        end
        on :zoom_in do
          controller :"community--assistant-ui-elements-mermaid-diagram" do
            action :zoom_in, on: :click
          end
        end
        on :zoom_out do
          controller :"community--assistant-ui-elements-mermaid-diagram" do
            action :zoom_out, on: :click
          end
        end
        on :reset do
          controller :"community--assistant-ui-elements-mermaid-diagram" do
            action :reset, on: :click
          end
        end
        on :close do
          controller :"community--assistant-ui-elements-mermaid-diagram" do
            target :close
            action :close, on: :click
          end
        end
      end

      option :code, :string, default: "", doc: "The Mermaid source, without the ``` fence."
      option :streaming, :boolean, default: false, doc: "Shows a skeleton instead of the diagram while the source is still arriving."
      option :library, :string, default: LIBRARY,
        doc: "Where beautiful-mermaid's ES module is imported from: a URL, or a bare specifier the host's importmap pins (\"beautiful-mermaid\")."

      part "assistant-ui-elements-mermaid-diagram", "The root: a relative box holding the diagram and its maximize button; data-state is pending, rendered or error"
      part "assistant-ui-elements-mermaid-diagram-skeleton", "Three pulsing boxes joined by lines, shown while streaming and until the first draw"
      part "assistant-ui-elements-mermaid-diagram-fallback", "The source in a pre: shown when the diagram cannot be drawn, and without scripts"
      part "assistant-ui-elements-mermaid-diagram-diagram", "The drawn SVG, its styles scoped to this diagram"
      part "assistant-ui-elements-mermaid-diagram-trigger", "The maximize button, top right, shown on hover and focus"
      part "assistant-ui-elements-mermaid-diagram-overlay", "The full-screen modal dialog with its own background"
      part "assistant-ui-elements-mermaid-diagram-toolbar", "Zoom in, zoom out, reset and close, top right of the overlay"

      private

      def root_attributes
        super("data-state" => streaming ? "streaming" : "pending")
      end

      def source = code.to_s.strip

      # A URL library is fetched with the page; a bare specifier is the
      # host's importmap's to preload.
      def preload_library? = library.to_s.match?(%r{\A(?:https?:/|/)})

      def label(key, default) = t("community.assistant_ui_elements_mermaid_diagram.#{key}", default:)
    end
  end
end
