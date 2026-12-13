# frozen_string_literal: true

module Community
  module KiboUiCombobox
    # A searchable picker over a list of entries: an outline trigger that
    # reads "Select framework..." (or the chosen entry's label) beside a
    # muted up-and-down chevron, opening a list as wide as the trigger
    # with a "Search framework..." box above the entries and "No framework
    # found." when a query matches nothing. type: makes the words. With
    # create_new:, a query that matches nothing offers
    # Create new framework: "<query>" in the list instead; choosing it adds
    # the entry to the list in the page, picks it and closes the list.
    #
    # Poetry's Combobox does the picking, the filtering, the keyboard and
    # the form field (name:). The controller dispatches
    # community--kibo-ui-combobox:change with { value } when a person picks
    # an entry, :toggle with { open } when a person opens or closes the
    # list, and :create with { value } for an entry a person creates. A
    # script that writes the root's value (or open) value moves it with no
    # event.
    #
    # Adapted from Kibo UI's combobox (MIT, Copyright (c) 2023 — Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The React version
    # is a compound of a provider, a trigger, the content and its input,
    # list, items and create button; this one renders them from data: and
    # takes the callbacks as events.
    #
    # @example A framework picker in a form
    #   <%= form_with model: @project do |form| %>
    #     <%= kibo_ui_combobox(data: [{ label: "Rails", value: "rails" }, { label: "Hanami", value: "hanami" }],
    #                          type: "framework", value: @project.framework, name: "project[framework]") %>
    #   <% end %>
    # @example A wider trigger that can create an entry nothing matches
    #   <%= kibo_ui_combobox(data: @tags.map { { label: it.name, value: it.slug } }, type: "tag",
    #                        create_new: true, trigger_class: "w-[300px]") %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_combobox

      IDENTIFIER = "community--kibo-ui-combobox"

      # The words a host can translate under community.kibo_ui_combobox.
      WORDS = {
        placeholder: "Select %{type}...", search: "Search %{type}...", empty: "No %{type} found.",
        create: "Create new %{type}: \"%{query}\""
      }.freeze

      AGENT_RULES = [
        "data: is an array of { label:, value: } hashes, at least one; values are unique. type: names an entry " \
        "(\"framework\") and makes the trigger's, the search box's and the empty list's words.",
        "value: is the chosen entry's value; name: submits it in a form. Listen for " \
        "community--kibo-ui-combobox:change (detail { value }) to act on a person's pick.",
        "create_new: true offers to create an entry a query matches nothing of; :create (detail { value }) " \
        "carries it, and it lives in the page only, so persist it from that event."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :value, from: :value_payload
            value :open
            value :create_label, from: :create_label_template, if: :create_new
            action :changed, on: "poetry:combobox:change"
            action :selected, on: "poetry:combobox:select"
            action :opened, on: "poetry:combobox:open"
            action :closed, on: "poetry:combobox:closed"
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :create do
          controller(IDENTIFIER.to_sym) { target :create }
        end
      end

      option :data, ActiveModel::Type::Value.new, default: [].freeze,
                                                  doc: "The entries: { label:, value: } hashes (string keys work)."
      option :type, :string, default: "item", doc: "What an entry is (\"framework\"), for the words."
      option :value, :string, doc: "The chosen entry's value; none chosen when blank."
      option :open, :boolean, default: false, doc: "Renders the list open."
      option :name, :string, doc: "The form parameter the chosen value submits as."
      option :id, :string, doc: "The trigger's DOM id, for a label and for a page control that names the combobox."
      option :label, :string, doc: "The trigger's accessible name; type: with a capital when blank."
      option :placeholder, :string, doc: "The trigger's words while nothing is chosen; \"Select <type>...\" when blank."
      option :search_placeholder, :string, doc: "The search box's placeholder; \"Search <type>...\" when blank."
      option :empty_text, :string, doc: "What the list says when nothing matches; \"No <type> found.\" when blank."
      option :create_new, :boolean, default: false,
                                    doc: "Offers Create new <type>: \"<query>\" when a query matches nothing."
      option :trigger_class, :string, doc: "Classes for the trigger, such as a width (w-[300px], w-full)."

      validates :type, presence: true
      validate :entries_present

      part "kibo-ui-combobox", "The root around Poetry's Combobox and the create row's template"
      part "kibo-ui-combobox-create", "The template of the create row's plus and words: the controller builds the " \
                                      "row from an entry of the list and it"

      # The entries read from data:, with string labels and values.
      #
      # @return [Array<Hash{Symbol => String}>]
      def entries
        @entries ||= Array(data).map do |entry|
          entry = entry.to_h.with_indifferent_access
          { label: entry[:label].to_s, value: entry[:value].to_s }
        end
      end

      # The chosen value for the controller.
      # @api private
      def value_payload = value.to_s

      # The create row's words with the query left for the controller.
      # @api private
      def create_label_template = say(:create, query: "%{query}")

      private

      def say(key, **) = t("community.kibo_ui_combobox.#{key}", type: type, default: WORDS.fetch(key), **)

      # Poetry's Combobox with the original's words, trigger and width.
      def combobox
        Poetry::Ui::Combobox::Component.new(
          { value: value.to_s, name: name.presence, id: id.presence, open: open,
            placeholder: placeholder.presence || say(:placeholder),
            search_placeholder: search_placeholder.presence || say(:search),
            width: classnames(css(:trigger), trigger_class), "aria-label": label.presence || type.upcase_first }.compact
        )
      end

      # An entry of the list, also found by its value as the original's is.
      def item_options(entry)
        { value: entry[:value], keywords: [ entry[:value] ], class: css(:item), "data-kibo-ui-combobox-item": "" }
      end

      def create_attributes = { "data-slot" => "kibo-ui-combobox-create" }.merge(stimulus_attributes_for(:create))

      def entries_present
        errors.add(:data, "must hold at least one { label:, value: } entry") if entries.empty?
      end
    end
  end
end
