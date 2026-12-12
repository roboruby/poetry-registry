# frozen_string_literal: true

module Community
  module AstryxComponentField
    # A form field round one control the block renders: a label, a
    # description under it, the control, and a status message, wired
    # together. The block takes the field and spreads
    # field.control_attributes on its control: the id the label points at,
    # aria-describedby naming the description and the status,
    # aria-invalid for an error and aria-required for a required field.
    #
    # The label is 14/20 medium in the foreground, with an icon before it
    # (label_icon:), a "∙ Required" or "∙ Optional" mark after it in 12/20
    # muted type, and an info tip after it (label_tooltip:, named "About
    # <label>"). label_hidden: keeps the label and the description for
    # assistive technology only; disabled: dims the label. group: makes
    # the label a span the control names itself by (aria-labelledby), for
    # a radio group or a list of checkboxes.
    #
    # The status is astryx_component_field_status. Attached (the default)
    # it tucks under the control by half the control's height and is
    # painted below it, the part under the control covered in the page's
    # background; detached it floats under the control with its glyph;
    # tooltip renders no box and keeps the message for assistive
    # technology only.
    #
    # The root is Poetry's field (data-slot "field", data-orientation
    # "vertical") and the label is its field-label part, so the field sits
    # in the astryx-component-form-layout item's layouts as one of its own
    # fields in every direction. Inside a layout whose
    # default_optionality: is :required the required mark hides, and
    # inside one whose default is :optional the optional mark does: only
    # the exception is marked.
    #
    # live_status: true is the seam for a status a host's script sets in
    # the browser. The field then carries a controller and renders the
    # message box for each status in a <template>; a host writes the
    # field's status and message values, and the controller stamps the
    # box, its words written in, and flips data-invalid, aria-invalid and
    # aria-describedby with it. A control port that passes live_status:
    # on (text input, selector, radio list) adds its own edge and glyph
    # templates, which the same controller flips. Without it the field
    # renders no template and no JavaScript.
    #
    # Adapted from Astryx's Field and FieldLabel (MIT, Copyright (c) 2026
    # Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Field/Field.tsx and FieldLabel.tsx at v0.7.22, the
    # marks' resolution from hooks/useResolvedRequired.ts.
    #
    # @example An email field with a description, required
    #   <%= astryx_component_field(id: "email", label: "Email", description: "We will never share your email.", required: true) do |field| %>
    #     <%= poetry_input(type: "email", name: "email", placeholder: "you@example.com", **field.control_attributes) %>
    #   <% end %>
    #
    # @example An error attached under the control
    #   <%= astryx_component_field(id: "username", label: "Username", status: :error, status_message: "This username is taken") do |field| %>
    #     <%= poetry_input(name: "username", value: "ada", class: "bg-background", **field.control_attributes) %>
    #   <% end %>
    #
    # @example A status a host's script sets: it writes
    #   data-community--astryx-component-field-status-value ("error") and
    #   -message-value ("This username is taken") on the field's root
    #   <%= astryx_component_field(id: "handle", label: "Handle", live_status: true) do |field| %>
    #     <%= poetry_input(name: "handle", **field.control_attributes) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_field

      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      CONTROLLER = :"community--astryx-component-field"

      # The original's English, the default of each lookup.
      ENGLISH = { required: "Required", optional: "Optional", label_tooltip: "About %{label}" }.freeze

      AGENT_RULES = [
        "Spread field.control_attributes on the control in the block: never hand-write its id, aria-describedby or aria-invalid.",
        "An attached status (the default) suits a bordered control of fixed height; use status_variant: :detached under checkboxes, switches and sliders.",
        "Pass required: true on every required field: inside a form layout whose default_optionality: is :required its mark hides, " \
        "and aria-required stays.",
        "A status set in the browser: pass live_status: true and write the root's status and message values from the host's " \
        "script; never copy a status's markup in."
      ].freeze

      requires_content "the control, spreading field.control_attributes"

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register if: :live_status
            value :status, from: :status_name, if: :live_status
            value :message, from: :message_text, if: :live_status
            action :morphed, on: "turbo:morph-element", if: :live_status
          end
        end
        on(:status_template) { controller(CONTROLLER) { target :status_template } }
      end

      option :id, :string, required: true,
                           doc: "The control's DOM id: the label's for, and the start of the description's, status's and label's ids."
      option :label, :string, required: true, doc: "The label's text, always rendered for assistive technology."
      option :label_hidden, :boolean, default: false,
                                      doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the control."
      option :required, :boolean, default: false,
                                  doc: "Shows the Required mark and sets aria-required on the control."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the label; disable the control itself too (poetry_input's disabled:)."
      option :label_icon, :symbol, format: :"icon-name", doc: "An icon before the label's text, by its Lucide name."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label, named \"About <label>\"."
      option :status, :symbol, doc: "The status: error, warning or success; error sets aria-invalid on the control."
      option :status_message, :string, doc: "The status's message, shown in a tinted box."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the control; detached floats it with a glyph; " \
                                            "tooltip shows no box and keeps the message for assistive technology."
      option :group, :boolean, default: false,
                               doc: "The control is a group (a radio group, a list of checkboxes): the label is a span and the " \
                                    "control names itself with aria-labelledby."
      option :live_status, :boolean, default: false,
                                     doc: "The status can change in the browser: the field renders each status's message box in a " \
                                          "<template> and a controller that stamps it when a host writes the root's status and " \
                                          "message values."

      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }

      part "field", "Poetry's field as the root: the label, the description, the control and the status in one column",
           states: {
             "data-orientation" => { condition: "always - vertical, the orientation a form layout reaches",
                                     values: %w[vertical] },
             "data-invalid" => { condition: "always - true when status: is error", values: %w[true false] },
             "data-label-hidden" => { condition: "set when label_hidden: is", values: %w[true] }
           }
      part "field-label", "The label (a span with group:): icon, text and mark",
           states: { "data-disabled" => { condition: "set when disabled: is", values: %w[true] } }
      part "astryx-component-field-label-row", "With label_tooltip: the row holding the label and its info tip"
      part "astryx-component-field-mark", "The \"∙ Required\" or \"∙ Optional\" mark inside the label",
           states: { "data-mark" => { condition: "always - which mark", values: %w[required optional] } }
      part "astryx-component-field-description", "The description under the label"
      part "astryx-component-field-control", "Attached: the column holding the control and the status tucked under it"
      part "astryx-component-field-message", "The tooltip variant's message, for assistive technology only"
      part "astryx-component-field-status-template", "With live_status: the message box of one status, which the controller " \
                                                     "stamps in the box's place",
           states: { "data-status" => { condition: "always - the status it holds", values: STATUSES.map(&:to_s) } }

      # Raises without the control.
      # @api private
      def before_render
        ensure_content!
      end

      # Poetry's field as the root, holding the label, the description, the
      # control and the status.
      # @api private
      def call
        render(Poetry::Ui::Field::Component.new(**field_options)) { safe_join(parts) }
      end

      # What the control spreads: its id, the description and the status in
      # aria-describedby, aria-invalid for an error, aria-required for a
      # required field, and aria-labelledby for a group. With live_status:
      # it also marks the control as the one the controller keeps
      # aria-invalid and aria-describedby on.
      def control_attributes
        attrs = { "id" => id }
        attrs["aria-labelledby"] = label_id if group
        described = [ (description_id if description.present?), (status_id if message?) ].compact
        attrs["aria-describedby"] = described.join(" ") if described.any?
        attrs["aria-invalid"] = true if error?
        attrs["aria-required"] = true if required && !optional
        attrs["data-#{CONTROLLER}-target"] = "control" if live_status
        attrs
      end

      # The status the controller starts from, "" without one.
      # @api private
      def status_name = status.to_s

      # The message the controller starts from, "" without one.
      # @api private
      def message_text = status.present? ? status_message.to_s : ""

      # The description's id, the original's "<id>-desc".
      def description_id = "#{id}-desc"

      # The status message's id, the original's "<id>-status".
      def status_id = "#{id}-status"

      # The label's id, named by a group's aria-labelledby.
      def label_id = "#{id}-label"

      # The root's attributes: the hidden label's flag beside the host's.
      def root_attributes
        super(label_hidden ? { "data-label-hidden" => "true" } : {})
      end

      private

      # Poetry's field takes this component's identity, classes and the
      # host's attributes, and keeps its own slot and orientation.
      def field_options
        attrs = root_attributes.except("data-component", "data-slot").transform_keys(&:to_sym)
        { id:, required: required && !optional, invalid: error?, identity: self.class.component_title, **attrs }
      end

      def parts
        [ label_tooltip.present? ? label_row : label_tag, description_tag, *control_and_status ]
      end

      def error? = status&.to_sym == :error
      def message? = status.present? && status_message.present?
      def variant = status_variant.to_sym

      # The label: a label pointing at the control, or a span for a group.
      def label_tag
        data = { slot: "field-label" }
        data[:disabled] = "true" if disabled
        attrs = { class: css(:label), data: }
        return content_tag(:span, label_content, id: label_id, **attrs) if group

        render(Poetry::Ui::Label::Component.new(for_id: id, **attrs).with_content(label_content))
      end

      # The icon, the text and the mark.
      def label_content
        icon = render(Poetry::Ui::Icon::Component.new(name: label_icon)) if label_icon
        safe_join([ icon, label, mark ].compact)
      end

      # The mark after the text: optional wins over required.
      def mark
        kind = if optional then :optional
        elsif required then :required
        end
        return unless kind

        dot = content_tag(:span, " ∙ ", "aria-hidden": "true")
        element_tag(:span, safe_join([ dot, say(kind) ]), **element_attributes(:mark, { "data-mark" => kind.to_s }))
      end

      # The label and its info tip in one row: a button inside the label
      # would also reach the control, so the tip sits beside it.
      def label_row
        tip = render(Community::AstryxComponentInfoTip::Component.new(label: say(:label_tooltip, label:), id: "#{id}-tip")) do
          label_tooltip
        end
        element_tag(:div, safe_join([ label_tag, tip ]), **element_attributes(:label_row))
      end

      def description_tag
        return if description.blank?

        element_tag(:span, description, **element_attributes(:description, { "id" => description_id }))
      end

      # Attached: the control and the status in one column. Detached: both
      # straight in the field. Tooltip: the message for assistive
      # technology only.
      def control_and_status
        case variant
        when :attached
          [ element_tag(:div, safe_join([ content, status_box, *status_templates ].compact), **element_attributes(:control)) ]
        when :detached then [ content, status_box, *status_templates ]
        else [ content, (tooltip_message(status_message) if message?), *status_templates ]
        end
      end

      def status_box
        return unless message?

        status_view(status, status_message)
      end

      def status_view(type, words)
        render(Community::AstryxComponentFieldStatus::Component.new(type:, message: words, variant:, id: status_id))
      end

      def tooltip_message(words)
        element_tag(:span, words, **element_attributes(:message, { "id" => status_id }))
      end

      # With live_status: each status's message box (the tooltip variant's
      # hidden message), behind the box's place. Its words are the status's
      # name until the controller writes the host's message in.
      def status_templates
        return [] unless live_status

        STATUSES.map do |type|
          model = variant == :tooltip ? tooltip_message(type.to_s) : status_view(type, type.to_s)
          element_tag(:template, model, **element_attributes(:status_template, { "data-status" => type.to_s }))
        end
      end

      def say(key, **values)
        t("community.astryx_component_field.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
