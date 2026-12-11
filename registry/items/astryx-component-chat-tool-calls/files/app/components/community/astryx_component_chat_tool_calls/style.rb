# frozen_string_literal: true

module Community
  module AstryxComponentChatToolCalls
    # The classes the item's stylesheet reads. The root carries the badge
    # and icon restyles' scopes, so the node badge wears the original's
    # pill and the glyphs their 1.5 stroke at the original's sizes (12px,
    # the wrench of the open header 16px). The header and a row with detail
    # are the collapsibles' composed buttons, the panels their content.
    class Style < Poetry::Core::Style
      base "astryx-component-chat-tool-calls astryx-component-badge astryx-component-icon"

      element :group, "astryx-component-chat-tool-calls-group"
      element :header, "astryx-component-chat-tool-calls-header"
      element :panel, "astryx-component-chat-tool-calls-panel"
      element :list, "astryx-component-chat-tool-calls-list"
      element :call, "astryx-component-chat-tool-calls-call"
      element :row, "astryx-component-chat-tool-calls-row"
      element :toggle, "astryx-component-chat-tool-calls-row astryx-component-chat-tool-calls-toggle"
      element :detail, "astryx-component-chat-tool-calls-detail"
      element :status, "astryx-component-chat-tool-calls-status"
      element :status_glyph, "astryx-component-icon-xsm"
      element :name, "astryx-component-chat-tool-calls-name"
      element :node, "astryx-component-chat-tool-calls-node"
      element :node_label, "astryx-component-badge-label"
      element :target, "astryx-component-chat-tool-calls-target"
      element :stats, "astryx-component-chat-tool-calls-stats"
      element :additions, "astryx-component-chat-tool-calls-additions"
      element :deletions, "astryx-component-chat-tool-calls-deletions"
      element :duration, "astryx-component-chat-tool-calls-duration"
      element :group_icon, "astryx-component-chat-tool-calls-group-icon"
      element :group_glyph, "astryx-component-icon-sm"
      element :label, "astryx-component-chat-tool-calls-label"
      element :count, "astryx-component-chat-tool-calls-count"
      element :count_glyph, "astryx-component-icon-xsm"
      element :count_number, ""
      element :chevron, "astryx-component-chat-tool-calls-chevron"
      element :chevron_glyph, "astryx-component-icon-xsm"
    end
  end
end
