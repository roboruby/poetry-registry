# frozen_string_literal: true

module Community
  module AstryxComponentFormLayout
    # A layout container for form fields: it places them and spaces them,
    # and holds no state and submits nothing (wrap it in a form for that).
    # vertical stacks the fields 16px apart; horizontal sets its children
    # side by side in equal columns; horizontal_labels sets each field's
    # label in a column of its own, as wide as the longest label, beside
    # its control, hint and error, 12px between rows and 16px between the
    # columns, and stacks them as vertical does when the window is 480px
    # wide or less. Layouts nest: a horizontal row inside a vertical form.
    # The item's stylesheet reaches poetry_field's parts in the
    # horizontal_labels layout: a field whose orientation is :vertical
    # takes both columns as a subgrid, its label in the first, its other
    # parts in the second, the label's text on the baseline of the part
    # beside it. Any other child takes one cell, as in the original.
    # default_optionality and default_entry_error_behavior are context the
    # original's fields read; the root publishes them as data attributes.
    # No JavaScript.
    #
    # Adapted from Astryx's FormLayout (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/FormLayout/FormLayout.tsx and FormLayoutContext.ts
    # at v0.7.22, the field's part in horizontal-labels from
    # packages/core/src/Field/Field.tsx.
    #
    # @example A profile form, two fields paired in a row
    #   <%= form_with(model: @profile, builder: Poetry::Ui::FormBuilder) do |f| %>
    #     <%= astryx_component_form_layout do %>
    #       <%= astryx_component_form_layout(direction: :horizontal) do %>
    #         <%= f.input :first_name %>
    #         <%= f.input :last_name %>
    #       <% end %>
    #       <%= f.input :email %>
    #     <% end %>
    #   <% end %>
    #
    # @example A settings form, labels beside their controls
    #   <%= astryx_component_form_layout(direction: :horizontal_labels) do %>
    #     <%= poetry_field(id: "display_name", label_text: "Display name") do |field| %>
    #       <%= poetry_input(name: "display_name", value: "Jane Doe", **field.control_attributes) %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_form_layout

      DIRECTIONS = %i[vertical horizontal horizontal_labels].freeze
      OPTIONALITIES = %i[optional required].freeze
      ENTRY_ERROR_BEHAVIORS = %i[complete blur_or_enter].freeze

      AGENT_RULES = [
        "Wrap the layout in a form (form_with) for state and submission: the layout only places fields.",
        "Pair fields that belong together (first and last name; city, state and ZIP) in a horizontal layout nested in a vertical one.",
        "Use horizontal_labels for settings pages, as the outermost layout: its labels share one column only with fields that are its own children.",
        "In horizontal_labels, a poetry_field of orientation :vertical takes the label column; pass hint_position: :above for the original's hint above the control."
      ].freeze

      style :direction, default: :vertical, variants: DIRECTIONS,
                        doc: "vertical stacks the fields; horizontal sets them side by side in equal columns; " \
                             "horizontal_labels sets labels in a column beside their controls, stacking at 480px and below."

      option :default_optionality, :symbol,
             doc: "The state the form treats as its default (optional or required), published as " \
                  "data-default-optionality for fields that read it. Poetry's fields show no mark for it."
      option :default_entry_error_behavior, :symbol,
             doc: "When date, time and number fields show their own entry errors (complete or blur_or_enter), " \
                  "published as data-default-entry-error-behavior for fields that read it."

      validates :default_optionality, inclusion: { in: OPTIONALITIES }, allow_nil: true
      validates :default_entry_error_behavior, inclusion: { in: ENTRY_ERROR_BEHAVIORS }, allow_nil: true

      part "astryx-component-form-layout", "The container: its children are the fields it lays out",
           states: {
             "data-direction" => { condition: "always - the direction", values: %w[vertical horizontal horizontal-labels] },
             "data-default-optionality" => { condition: "set when default_optionality: is", values: %w[optional required] },
             "data-default-entry-error-behavior" => { condition: "set when default_entry_error_behavior: is",
                                                      values: %w[complete blur-or-enter] }
           }

      # The container, holding the fields.
      # @api private
      def call
        element_tag(:div, content || "", **root_attributes)
      end

      # The root's attributes: the direction, as the original reflects it,
      # and the two defaults its fields read, when set.
      def root_attributes
        attrs = { "data-direction" => direction.to_s.dasherize }
        attrs["data-default-optionality"] = default_optionality.to_s if default_optionality
        attrs["data-default-entry-error-behavior"] = default_entry_error_behavior.to_s.dasherize if default_entry_error_behavior
        super(attrs)
      end
    end
  end
end
