# frozen_string_literal: true

module Community
  module ReuiCascader
    # The cascader's tree, read once from items: and asked about by the
    # component as it renders. A node is a plain hash: value: and label:,
    # and optionally icon:, description:, children:, disabled:, count:,
    # keywords: and has_children: (a branch whose children a url: loads).
    # String keys work too; any other key stays on the node for a host's
    # own label block to read.
    #
    # It answers what the server renders: each node's depth, parent and
    # ancestors, whether it is a branch, its count, whether it is disabled
    # (its own flag or an ancestor's) or may be chosen, the selected
    # descendants under it, and which branches are partly chosen. The
    # controller answers the same questions in the browser from the rows.
    #
    # Adapted from ReUI's cascader-lib (MIT, Copyright (c) 2025 Keenthemes
    # Inc), https://github.com/keenthemes/reui.
    class Tree
      # One node, read from its hash. raw is the hash as given.
      Node = Data.define(:value, :label, :icon, :description, :children, :disabled, :count, :keywords,
                         :has_children, :raw)

      # @return [Array<Node>] every node, depth first, as the rows run
      attr_reader :all

      # @param items [Array<Hash>] the nodes, each with its children:
      # @param parent [String, nil] the value the top level hangs under: a
      #   level a url: answers is read under its parent's value
      def initialize(items, parent: nil)
        @all = []
        @by_value = {}
        @parent_of = {}
        @depth_of = {}
        @children_of = Hash.new { |hash, key| hash[key] = [] }
        @root_key = parent
        walk(Array(items), parent, 0)
      end

      # The node with a value, or nil.
      def [](value) = @by_value[value.to_s]

      # The top level's nodes.
      def roots = @children_of[@root_key]

      # A node's children, in order.
      def children(node) = @children_of[node.value]

      # The value of a node's parent; nil at the top.
      def parent_value(node) = @parent_of[node.value]

      # How deep a node sits, the top level 0.
      def depth(node) = @depth_of[node.value]

      # A node's ancestors and the node, top first.
      def path(value)
        chain = []
        node = self[value]
        while node
          chain.unshift(node)
          node = self[@parent_of[node.value]]
        end
        chain
      end

      # Whether a node opens a level: it has children, or has_children:
      # says a url: will load them.
      def branch?(node) = node.has_children || children(node).any?

      # Whether a branch's children are still to be loaded.
      def unloaded?(node) = node.has_children && children(node).empty?

      # The number a branch shows: count: when given, else its children.
      def count(node) = node.count || children(node).size

      # Disabled by its own flag or any ancestor's: a disabled branch keeps
      # its whole subtree shut.
      def disabled?(node) = path(node.value).any?(&:disabled)

      # Whether a node may be chosen: :leaf (leaves only), :any, or a
      # callable asked with the node's hash. A disabled node never may.
      def selectable?(node, rule)
        return false if disabled?(node)
        return rule.call(node.raw) if rule.respond_to?(:call)
        return true if rule.to_s == "any"

        !branch?(node)
      end

      # How many chosen values sit under each value, at any depth.
      #
      # @param selected [Array<String>]
      # @return [Hash{String => Integer}]
      def selected_descendants(selected)
        counts = Hash.new(0)
        selected.each do |value|
          node = self[value]
          next unless node

          parent = @parent_of[node.value]
          while parent
            counts[parent] += 1
            parent = @parent_of[parent]
          end
        end
        counts
      end

      # A node's place among its siblings, for a tree row:
      # [the number of siblings, its place among them from 1].
      def position(node)
        siblings = @children_of[@parent_of[node.value]]
        [ siblings.size, siblings.index(node).to_i + 1 ]
      end

      # Every ancestor value of the nodes, for opening a tree onto them.
      def ancestor_values(values)
        values.flat_map { |value| path(value)[0...-1].map(&:value) }.uniq
      end

      private

      def walk(nodes, parent, depth)
        nodes.each do |hash|
          node = read(hash)
          next if node.value.empty? || @by_value.key?(node.value)

          @by_value[node.value] = node
          @parent_of[node.value] = parent
          @depth_of[node.value] = depth
          @all << node
          @children_of[parent] << node
          walk(node.children, node.value, depth + 1)
        end
      end

      def read(hash)
        hash = hash.to_h.transform_keys(&:to_sym)
        Node.new(value: hash[:value].to_s, label: (hash[:label] || hash[:value]).to_s, icon: hash[:icon],
                 description: hash[:description].presence, children: Array(hash[:children]),
                 disabled: hash[:disabled] ? true : false, count: hash[:count]&.to_i,
                 keywords: Array(hash[:keywords]).map(&:to_s), has_children: hash[:has_children] ? true : false,
                 raw: hash)
      end
    end
  end
end
