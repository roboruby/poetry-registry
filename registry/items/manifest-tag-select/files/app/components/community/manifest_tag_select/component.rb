# frozen_string_literal: true

module Community
  module ManifestTagSelect
    # Tag pills a person picks one (single) or several (multiple) of. A
    # chosen tag fills dark and shows a check; "Clear selection (n)" appears
    # while something is chosen, and the Validate button is enabled with the
    # count. Validate dispatches community--manifest-tag-select:submit with
    # { selected }, the chosen tag ids, for the page to act on.
    #
    # Adapted from manifest-ui's tag-select (MIT, Copyright (c) 2026 MNFST,
    # Inc), https://github.com/mnfst/manifest-ui. The original's per-tag
    # color option was never rendered (all tags use neutral colors), so it
    # is not carried over.
    #
    # @example Filter by status
    #   <%= manifest_tag_select(tags: [{ id: "1", label: "Important" }, { id: "2", label: "Done" }]) %>
    class Component < Poetry::Core::Component
      helper :manifest_tag_select

      DEMO = [
        { id: "1", label: "Important" },
        { id: "2", label: "In Progress" },
        { id: "3", label: "Done" }
      ].freeze

      AGENT_RULES = [
        "tags: is a list of { id:, label: } hashes. With no tags: the demo tags show.",
        "selected: is a list of tag ids chosen on first render; mode: :single keeps at most one.",
        "Validate only dispatches community--manifest-tag-select:submit with { selected }; the host page posts the choice."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-tag-select" do
            register
            value :multiple, from: :multiple?
            value :label, from: :validate_label
          end
        end
        on :tag do
          controller :"community--manifest-tag-select" do
            target :tag
            action :toggle, on: :click
          end
        end
        on :clear do
          controller :"community--manifest-tag-select" do
            target :clear
            action :clear, on: :click
          end
        end
        on :validate do
          controller :"community--manifest-tag-select" do
            target :validate
            action :submit, on: :click
          end
        end
      end

      option :tags, ActiveModel::Type::Value.new, doc: "The tags as a list of { id:, label: } hashes."
      option :mode, :string, default: "multiple", doc: "multiple or single."
      option :selected, ActiveModel::Type::Value.new, doc: "The ids of the tags chosen on first render."
      option :show_clear, :boolean, default: true, doc: "Shows the Clear selection link while something is chosen."
      option :show_validate, :boolean, default: true, doc: "Shows the Validate button."
      option :validate_label, :string, default: "Validate selection", doc: "The Validate button's text."

      part "manifest-tag-select", "The card holding the tags and actions"
      part "manifest-tag-select-tag", "One tag pill, data-selected when chosen"

      private

      def multiple? = mode.to_s != "single"

      def rows
        @rows ||= Array(tags.nil? ? DEMO : tags).each_with_index.map do |tag, index|
          row = tag.to_h.with_indifferent_access
          row[:id] = (row[:id].presence || "tag-#{index}").to_s
          row
        end
      end

      def chosen
        @chosen ||= begin
          ids = Array(selected).map(&:to_s).uniq & rows.map { _1[:id] }
          multiple? ? ids : ids.first(1)
        end
      end

      def chosen?(row) = chosen.include?(row[:id])

      def validate_text = chosen.empty? ? validate_label : "#{validate_label} (#{chosen.size})"
    end
  end
end
