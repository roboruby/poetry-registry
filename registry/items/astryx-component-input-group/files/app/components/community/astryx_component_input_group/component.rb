# frozen_string_literal: true

module Community
  module AstryxComponentInputGroup
    # An input joined with prefix and suffix addons in one row: text cells,
    # the input and action buttons share their borders, the outer corners
    # round and the inner ones are square. A focused member rises above
    # its neighbours, so its focus ring shows in full.
    #
    # The group is a field (astryx_component_field with group: true): its
    # label is a span that names the row, which is role="group",
    # aria-labelledby the label and aria-describedby the description and
    # the status. The status shows detached under the row. The block takes
    # the group and renders the members in order: group.text("$") for a
    # bordered, muted text cell, the host's poetry_input spreading
    # group.input_attributes (its id, aria-labelledby naming the group's
    # label and then input_label:, aria-describedby and aria-required), and
    # poetry_button for an action.
    #
    # size: sets the row's height (28, 32 or 36px) and every member fills
    # it. status: shows status_message: under the row and sets the row's
    # data-status; no member's border changes, and a host's stylesheet
    # can style the row from data-status. disabled: dims the row to half
    # and marks it aria-disabled; disable each control too. No JavaScript
    # of its own.
    #
    # Adapted from Astryx's InputGroup and InputGroupText (MIT, Copyright
    # (c) 2026 Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/InputGroup/InputGroup.tsx, InputGroupText.tsx and
    # groupStyles.ts at v0.7.22, the row heights from
    # Field/inputStyles.stylex.ts, the end corners from
    # privateAttributes/tooltipDescription.stylex.ts.
    #
    # @example A price with a currency prefix
    #   <%= astryx_component_input_group(id: "price", label: "Price", input_label: "Amount") do |group| %>
    #     <%= group.text("$") %>
    #     <%= poetry_input(name: "price", placeholder: "0.00", **group.input_attributes) %>
    #   <% end %>
    #
    # @example A search with an action, and an error under it
    #   <%= astryx_component_input_group(id: "query", label: "Search", input_label: "Query", status: :error, status_message: "Enter a query") do |group| %>
    #     <%= poetry_input(type: "search", name: "q", **group.input_attributes) %>
    #     <%= poetry_button(type: :submit) { "Search" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_input_group

      SIZES = %i[sm md lg].freeze
      STATUSES = %i[error warning success].freeze

      AGENT_RULES = [
        "Render the members in the block, in order: group.text(\"$\") for a text cell, one poetry_input spreading " \
        "group.input_attributes, poetry_button for an action. One input per group.",
        "Name the input with input_label: (read after the group's label); never hand-write its id or aria attributes.",
        "With disabled: true, disable every control in the group too."
      ].freeze

      requires_content "the members: group.text cells, one poetry_input spreading group.input_attributes, buttons"

      option :id, :string, required: true,
                           doc: "The row's DOM id; the label's, description's, status's and input's ids start with it."
      option :label, :string, required: true, doc: "The group's label, the row's accessible name."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :input_label, :string, doc: "The input's own name, read after the group's label (\"Price Amount\"); never shown."
      option :description, :string, doc: "Help text between the label and the row."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required on the input."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :size, :symbol, default: :md, doc: "The row's height: sm 28px, md 32px, lg 36px; every member fills it."
      option :status, :symbol, doc: "error, warning or success: the row's data-status; no member's border changes."
      option :status_message, :string, doc: "The status's message, shown detached under the row."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the row and the label and marks the row aria-disabled; disable each control too."

      validates :size, inclusion: { in: SIZES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true

      part "astryx-component-input-group", "The role=group row whose direct children are the joined members; " \
                                           "aria-disabled=\"true\" when disabled: is",
           states: {
             "data-size" => { condition: "always - the row's height", values: SIZES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) }
           }
      part "astryx-component-input-group-text", "A text cell (group.text): bordered, muted, joined like the other members"
      part "astryx-component-input-group-input-label", "The input's own name (input_label:), for assistive technology only"

      # Raises without the members.
      # @api private
      def before_render
        ensure_content!
      end

      # The field round the row, and the input's hidden name beside it.
      # @api private
      def call
        render(field) { safe_join([ element_tag(:div, content, **root_attributes), input_label_tag ].compact) }
      end

      # A text cell: a currency, a protocol, a unit or an icon, joined to
      # its neighbours. Plain text, not part of the input's name.
      def text(value)
        element_tag(:div, value, **element_attributes(:text))
      end

      # What the input spreads: its id, its name (the group's label, then
      # input_label:), the description and the status, and aria-required
      # for a required group.
      def input_attributes
        attrs = { "id" => input_id, "aria-labelledby" => [ field.label_id, (input_label_id if input_label.present?) ].compact.join(" ") }
        attrs["aria-describedby"] = described_by if described_by
        attrs["aria-required"] = "true" if required && !optional
        attrs
      end

      # The input's id.
      def input_id = "#{id}-input"

      # The row: role="group", named by the label, described by the
      # description and the status, its size and status as data.
      def root_attributes
        super({
          "id" => id, "role" => "group", "aria-labelledby" => field.label_id, "aria-describedby" => described_by,
          "aria-disabled" => ("true" if disabled), "data-size" => size.to_s, "data-status" => status&.to_s
        }.compact)
      end

      private

      # The field holding the label, the description, the row and its
      # detached status.
      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id:, label:, label_hidden:, description:, required:, optional:, disabled:, label_tooltip:,
          status:, status_message:, status_variant: :detached, group: true
        )
      end

      def described_by
        ids = [ (field.description_id if description.present?), (field.status_id if status.present? && status_message.present?) ]
        ids.compact.join(" ").presence
      end

      def input_label_id = "#{id}-input-label"

      def input_label_tag
        return if input_label.blank?

        element_tag(:span, input_label, **element_attributes(:input_label, { "id" => input_label_id }))
      end
    end
  end
end
