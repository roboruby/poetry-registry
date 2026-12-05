# frozen_string_literal: true

module Community
  module AssistantUiToolGroup
    # A collapsible wrapper around consecutive tool calls: a trigger reading
    # "N tool calls" with a chevron (and a spinning loader and shimmering
    # label while a call runs), over a panel that holds the host's tool-call
    # cards. Three looks: outline (bordered), ghost (bare, muted text) and
    # muted (tinted and bordered). The panel opens with a height animation
    # and its children fade in, one after another.
    #
    # Adapted from assistant-ui's tool-group (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Three calls, closed
    #   <%= assistant_ui_tool_group(count: 3, id: "tools_#{message.id}") do %>
    #     <%= render "tool_call", part: part %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_tool_group

      VARIANTS = %i[outline ghost muted].freeze

      AGENT_RULES = [
        "count: is the number of tool calls the block holds; the label reads '1 tool call' or 'N tool calls', or label: when one is passed.",
        "active: true while a call runs (spinner, shimmering label, data-status=running); the host flips it with a Turbo Stream replace of the element with id:.",
        "The block is the group's tool-call cards; each direct child fades in when the panel opens."
      ].freeze

      option :count, :integer, required: true, doc: "How many tool calls the group holds."
      option :label, :string, doc: "The trigger's words, in place of 'N tool calls'."
      option :active, :boolean, default: false, doc: "A call is running: the loader spins and the label shimmers."
      option :variant, :symbol, default: :outline, doc: "The look: outline, ghost or muted."
      option :open, :boolean, default: false, doc: "Starts expanded."
      option :id, :string, doc: "DOM id for a Turbo Stream replace."

      validates :variant, inclusion: { in: VARIANTS }

      part "assistant-ui-tool-group", "The group root, carrying data-variant and data-status"
      part "assistant-ui-tool-group-trigger", "The disclosure button"
      part "assistant-ui-tool-group-label", "The 'N tool calls' label"
      part "assistant-ui-tool-group-content", "The panel's inner column holding the cards"

      def label_text = label.presence || "#{count} tool #{count == 1 ? "call" : "calls"}"

      def status = active ? "running" : "complete"

      def root_attrs
        Poetry::Core::HTML::Attributes.merged(root_attributes, { id: id.presence, class: css(variant), data: { variant: variant, status: status } }).symbolize_keys
      end

      def trigger_attributes(wiring)
        Poetry::Core::HTML::Attributes.merged({ type: "button", class: trigger_class }, wiring).symbolize_keys
      end

      def trigger_class = css(:"trigger_#{variant}")

      def label_class = [ css(:"label_#{variant}"), (css(:shimmer) if active) ].compact.join(" ")

      def inner_class = css(:"inner_#{variant}")

      def panel_class = css(:panel)

      def collapsible_class = css(:collapsible)
    end
  end
end
