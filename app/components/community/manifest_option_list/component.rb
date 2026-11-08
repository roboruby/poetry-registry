# frozen_string_literal: true

module Community
  module ManifestOptionList
    # Compact pill options a person picks one (single) or several (multiple)
    # of. Each pill has a label, an optional description and lucide icon, and
    # can be disabled; a chosen pill fills dark, and in multiple mode shows a
    # check. Confirm dispatches community--manifest-option-list:submit with
    # { selected }, the chosen options, for the page to act on.
    #
    # Adapted from manifest-ui's option-list (MIT, Copyright (c) 2026 MNFST,
    # Inc), https://github.com/mnfst/manifest-ui.
    #
    # @example Pick a shipping method
    #   <%= manifest_option_list(options: [
    #         { label: "Standard shipping", description: "3-5 business days" },
    #         { label: "Express shipping", description: "1-2 business days" }]) %>
    class Component < Poetry::Core::Component
      helper :manifest_option_list

      DEMO = [
        { label: "Standard shipping", description: "3-5 business days" },
        { label: "Express shipping", description: "1-2 business days" },
        { label: "Store pickup", description: "Available in 2h" }
      ].freeze

      AGENT_RULES = [
        "options: is a list of { label:, description:, icon:, disabled: } hashes; icon: is a lucide name. With no options: the demo shipping choices show.",
        "selected: is an index (single) or a list of indexes (multiple) chosen on first render.",
        "Confirm only dispatches community--manifest-option-list:submit with { selected }; the host page posts the choice."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-option-list" do
            register
            value :multiple, from: :multiple
          end
        end
        on :pill do
          controller :"community--manifest-option-list" do
            target :pill
            action :toggle, on: :click
          end
        end
        on :confirm do
          controller :"community--manifest-option-list" do
            target :confirm
            action :submit, on: :click
          end
        end
      end

      option :options, ActiveModel::Type::Value.new, doc: "The options as a list of { label:, description:, icon:, disabled: } hashes."
      option :multiple, :boolean, default: false, doc: "Lets several options be chosen."
      option :selected, ActiveModel::Type::Value.new, doc: "The index (or list of indexes) chosen on first render."
      option :submit, :boolean, default: true, doc: "Shows the Confirm button."
      option :confirm_label, :string, default: "Confirm", doc: "The Confirm button's text."

      part "manifest-option-list", "The card holding the pills and Confirm"
      part "manifest-option-list-pill", "One option pill, data-selected when chosen"

      private

      def rows
        @rows ||= Array(options.nil? ? DEMO : options).map { _1.to_h.with_indifferent_access }
      end

      def chosen
        @chosen ||= begin
          ids = Array(selected).map(&:to_i).select { _1.between?(0, rows.size - 1) && !rows[_1][:disabled] }.uniq
          multiple ? ids : ids.first(1)
        end
      end

      def chosen?(index) = chosen.include?(index)
    end
  end
end
