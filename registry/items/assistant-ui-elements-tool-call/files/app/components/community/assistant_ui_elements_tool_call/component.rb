# frozen_string_literal: true

module Community
  module AssistantUiElementsToolCall
    # A one-line disclosure for a tool call: a chevron, a shimmering active
    # label while it runs that swaps to the resting label when done, the
    # query in a mono chip, and a check at the end once it completes, or a
    # red X when it failed. The panel shows the request and the result. The
    # host re-renders the call by its id as it finishes.
    #
    # open: is the starting state; the collapsible toggles in the browser.
    #
    # Adapted from assistant-ui's elements-tool-call (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A finished call
    #   <%= assistant_ui_elements_tool_call(label: "Read file", active_label: "Reading file", query: "app/models/order.rb", request_text: "{...}", result: "...") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_tool_call

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "label: is the resting label, active_label: the one that shimmers while running: true.",
        "request_text: and result: are strings; result may be empty while running.",
        "failed: true ends a finished call with an X named Failed where the check would be; it shows nothing while running: is true.",
        "open: is the starting state only; the browser toggles it. Re-render by id: when running flips to false."
      ].freeze

      option :label, :string, doc: "The resting label, e.g. \"Read file\"."
      option :active_label, :string, doc: "The label while running, e.g. \"Reading file\"."
      option :query, :string, default: "", doc: "The query or target shown in the chip."
      option :request_text, :string, default: "", doc: "The request, shown in the panel."
      option :result, :string, default: "", doc: "The result, shown in the panel."
      option :running, :boolean, default: false, doc: "The call is still running."
      option :failed, :boolean, default: false, doc: "The call failed: an X ends the line once it has stopped running."
      option :open, :boolean, default: false, doc: "The panel starts open."
      option :id, :string, doc: "The root DOM id, for a Turbo Stream to target."

      part "assistant-ui-elements-tool-call", "The root", states: { "data-running" => "true while running" }
      part "assistant-ui-elements-tool-call-trigger", "The disclosure button"
      part "assistant-ui-elements-tool-call-chevron", "The chevron"
      part "assistant-ui-elements-tool-call-label", "The swap label"
      part "assistant-ui-elements-tool-call-query", "The query chip"
      part "assistant-ui-elements-tool-call-check", "The completion check"
      part "assistant-ui-elements-tool-call-failed", "The X of a failed call"
      part "assistant-ui-elements-tool-call-panel", "The request and result field"
      part "assistant-ui-elements-tool-call-request", "The request text"
      part "assistant-ui-elements-tool-call-result", "The result text"

      def root_attributes
        attrs = { class: "w-full max-w-sm", "data-running" => running.to_s }
        attrs[:id] = id if id.present?
        super(attrs)
      end

      private

      def trigger_button(wiring, &)
        attrs = Poetry::Core::HTML::Attributes.merged(
          { type: "button", class: css(:trigger) }, wiring, { data: { slot: "assistant-ui-elements-tool-call-trigger" } }
        )
        content_tag(:button, attrs.symbolize_keys, &)
      end

      def collapsible_options
        { open: open, content_class: "#{SURFACES::COLLAPSE_PANEL} outline-none" }
      end

      def query_class = "#{SURFACES::MONO} #{css(:query)}"
      def label_heading_class = "#{SURFACES::MONO} text-muted-foreground mb-1"
      def panel_class = "#{SURFACES::FIELD} #{css(:panel)}"
    end
  end
end
