# frozen_string_literal: true

module Community
  module AssistantUiElementsFileTree
    # A changed-files card: "<n> files changed" with the added and removed
    # totals, then one indented row per node. Folders show a chevron and a
    # folder icon; files show a file icon and their +/- counts. Rows slide in
    # from the left; reduced motion shows them at once.
    #
    # nodes: are hashes {path:, name:, depth:, kind: "folder" | "file",
    # additions:, deletions:} (additions and deletions optional). Only the
    # first visible_count render, so a Turbo morph that raises it streams rows
    # in; each row carries data-path, so the rows already there stay put.
    #
    # Adapted from assistant-ui's elements-file-tree (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_elements_file_tree(nodes: nodes, visible_count: 8,
    #         total_additions: 75, total_deletions: 14) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_file_tree

      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "nodes: is a list of {path:, name:, depth:, kind: 'folder' | 'file', additions:, deletions:}; visible_count: limits how many render; the header counts every file node."
      ].freeze

      option :nodes, ActiveModel::Type::Value.new, default: [], doc: "Tree rows as {path:, name:, depth:, kind:, additions:, deletions:}."
      option :visible_count, :integer, default: 0, doc: "How many nodes show, from the first."
      option :total_additions, :integer, default: 0, doc: "The added-lines total in the header."
      option :total_deletions, :integer, default: 0, doc: "The removed-lines total in the header."

      part "assistant-ui-elements-file-tree", "The card"
      part "assistant-ui-elements-file-tree-header", "Count and totals"
      part "assistant-ui-elements-file-tree-count", "The files-changed label"
      part "assistant-ui-elements-file-tree-totals", "The +/- totals"
      part "assistant-ui-elements-file-tree-row", "One node",
           states: { "data-kind" => { condition: "the node's kind", values: %w[folder file] } }
      part "assistant-ui-elements-file-tree-name", "The node's name"
      part "assistant-ui-elements-file-tree-counts", "A file's +/- counts"

      private

      def entries
        Array(nodes).map { |node| node.to_h.transform_keys(&:to_sym) }
      end

      def file_count = entries.count { |node| node[:kind].to_s == "file" }

      def visible_nodes = RANGE.take(entries, visible_count)

      def indent(node)
        "padding-inline-start: #{(0.25 + node[:depth].to_f * 0.85).round(4).to_s.sub(/\.0\z/, "")}rem"
      end

      def row_attributes(node)
        element_attributes(:row, { "class" => css(:row), "data-path" => node[:path].to_s,
                                   "data-kind" => node[:kind].to_s == "folder" ? "folder" : "file",
                                   "style" => indent(node) })
      end

      def icon(name, css_key)
        helpers.poetry_icon(name: name, class: css(css_key), "aria-hidden": "true")
      end
    end
  end
end
