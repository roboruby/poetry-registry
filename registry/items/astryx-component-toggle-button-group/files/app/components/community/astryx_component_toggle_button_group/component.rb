# frozen_string_literal: true

module Community
  module AstryxComponentToggleButtonGroup
    # A row of separate toggle buttons that share a value: type: :single
    # lets one be pressed and pressing it again clears the value, type:
    # :multiple lets any number be pressed. The root is a role="group"
    # named by label:, and every member is a Poetry toggle (a button with
    # aria-pressed) wearing the astryx-component-toggle-button restyle, so
    # each keeps its own surface, its own Tab stop and its own press. The
    # group sets the default size and can disable every member; it never
    # re-enables a member that disables itself.
    #
    # Members are declared in the block with group.toggle(value:, label:,
    # icon:, pressed_icon:, icon_only:, filled:, size:, disabled:). A block
    # of <% group.toggle %> lines alone draws the members in a row. A block
    # that writes host markup (a wrapper, an overflow list) places each
    # member itself with <%= group.toggle(...) %>, at any depth, and the
    # group draws that markup as it is: the original's group reaches any
    # toggle below it. The selection is UI state: the group dispatches
    # community--astryx-component-toggle-button-group:change on its root with
    # detail.value, a string or nil in single mode and an array in multiple.
    #
    # Adapted from Astryx's ToggleButtonGroup (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/ToggleButton/ToggleButtonGroup.tsx and
    # ToggleButtonGroupContext.ts at v0.7.22, a member's reading of its group
    # from ToggleButton.tsx.
    #
    # @example Single select, one pressed
    #   <%= astryx_component_toggle_button_group(label: "View mode", value: "grid") do |group| %>
    #     <% group.toggle(value: "list", label: "List", icon: :list) %>
    #     <% group.toggle(value: "grid", label: "Grid", icon: :"layout-grid") %>
    #   <% end %>
    # @example Multiple select, vertical
    #   <%= astryx_component_toggle_button_group(label: "Status", type: :multiple, value: %w[active], orientation: :vertical) do |group| %>
    #     <% group.toggle(value: "active", label: "Active") %>
    #     <% group.toggle(value: "pending", label: "Pending") %>
    #   <% end %>
    # @example Members placed inside host markup
    #   <%= astryx_component_toggle_button_group(label: "Category", value: "All") do |group| %>
    #     <div class="flex flex-wrap gap-1">
    #       <% %w[All Layout Forms].each do |category| %>
    #         <div><%= group.toggle(value: category, label: category, size: :lg) %></div>
    #       <% end %>
    #     </div>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_toggle_button_group

      TYPES = %i[single multiple].freeze
      SIZES = %i[sm md lg].freeze
      ORIENTATIONS = %i[horizontal vertical].freeze
      # The original's sizes on Poetry's toggle size axis.
      TOGGLE_SIZES = { sm: :sm, md: :default, lg: :lg }.freeze

      AGENT_RULES = [
        "Declare the members with group.toggle(value:, label:, ...). <% group.toggle %> lines alone draw a row; " \
        "inside host markup (a wrapper, an overflow list's list.item) write <%= group.toggle %> where each goes.",
        "label: names the group for assistive technology and is never shown.",
        "Pass the pressed members as value: (a string or nil for single, an array for multiple), not as a pressed: on a member.",
        "Icon-only members pass icon_only: true; the label is then the toggle's accessible name."
      ].freeze

      requires_content "the members: group.toggle(value:, label:) for each"

      use_stimulus do
        on :root do
          controller :"community--astryx-component-toggle-button-group" do
            register
          end
        end
        # Every toggle group.toggle draws, wherever host markup places it.
        on :member do
          controller(:"community--astryx-component-toggle-button-group") { target :member }
        end
      end

      option :label, :string, required: true, doc: "The group's accessible name (aria-label), never shown."
      option :type, :symbol, default: :single, doc: "single presses one member at a time; multiple presses any number."
      option :value, ActiveModel::Type::Value.new,
             doc: "The pressed member's value (single, or nil), or an array of values (multiple)."
      option :size, :symbol, default: :md, doc: "The members' default size: sm, md or lg (28, 32 and 36px)."
      option :orientation, :symbol, default: :horizontal, doc: "horizontal wraps the members in a row; vertical stacks them."
      option :disabled, :boolean, default: false, doc: "Disables every member."

      validates :type, inclusion: { in: TYPES }
      validates :size, inclusion: { in: SIZES }
      validates :orientation, inclusion: { in: ORIENTATIONS }

      part "astryx-component-toggle-button-group",
           "The role=group row of toggles; it also carries the astryx-component-toggle-button scope class",
           states: {
             "data-type" => { condition: "always", values: TYPES.map(&:to_s) },
             "data-orientation" => { condition: "always", values: ORIENTATIONS.map(&:to_s) }
           }

      # Declares one member. value: is matched against the group's value:;
      # label: is its visible text, or with icon_only: true its accessible
      # name alone. icon: is a Lucide name; pressed_icon: is the one shown
      # while pressed (without it the icon stays), and filled: true fills it.
      # size: overrides the group's, and disabled: true disables this member.
      #
      # Returns the member's toggle, for host markup to place with
      # <%= group.toggle(...) %>. A <% group.toggle %> line leaves it to the
      # group's own row.
      def toggle(value:, label:, icon: nil, pressed_icon: nil, icon_only: false, filled: false, size: nil, disabled: false)
        raise ArgumentError, "astryx_component_toggle_button_group toggle needs a label:" if label.blank?
        raise ArgumentError, "toggle size: must be one of #{SIZES.join(', ')}" if size && SIZES.exclude?(size.to_sym)

        member = { value: value.to_s, label: label.to_s, icon:, pressed_icon:, icon_only:, filled:, size:, disabled: }
        render(toggle_for(member)).tap { |markup| members << markup }
      end

      # Runs the block that declares the members. Raises without one, and
      # when host markup leaves out a member it declared.
      # @api private
      def before_render
        content
        raise ArgumentError, "astryx_component_toggle_button_group needs at least one group.toggle" if members.empty?
        return unless hosted? && members.any? { |markup| content.exclude?(markup) }

        raise ArgumentError, "astryx_component_toggle_button_group: inside host markup, write <%= group.toggle(...) %> " \
                             "where each member goes; a <% group.toggle %> line there is never shown"
      end

      # The root's attributes: its role and name, and its type and direction.
      def root_attributes
        super("role" => "group", "aria-label" => label, "data-type" => type.to_s, "data-orientation" => orientation.to_s)
      end

      # The host's markup round the members, or the row of members.
      # @api private
      def call
        element_tag(:div, hosted? ? content : safe_join(members), **root_attributes)
      end

      private

      # Each member's toggle, in the order the block declared them.
      def members = @members ||= []

      # Whether the block wrote markup of its own round the members. A block
      # of <% group.toggle %> lines writes only whitespace, and its captured
      # content is then the value of its last line: the last toggle.
      def hosted?
        if @hosted.nil?
          markup = content.to_s.strip
          @hosted = markup.present? && markup != members.last.to_s
        end
        @hosted
      end

      # The values pressed at the start, as strings.
      def pressed_values = @pressed_values ||= Array(value).compact.map(&:to_s)

      def toggle_for(member)
        Poetry::Ui::Toggle::Component.new(
          pressed: pressed_values.include?(member[:value]),
          disabled: disabled || member[:disabled],
          label: member[:label],
          size: TOGGLE_SIZES.fetch((member[:size] || size).to_sym),
          "data-value" => member[:value],
          **stimulus_attributes_for(:member)
        ).with_content(member_content(member))
      end

      def member_content(member)
        parts = []
        parts << icon_for(member[:icon], "astryx-component-toggle-button-icon") if member[:icon]
        if member[:pressed_icon]
          pressed = "astryx-component-toggle-button-pressed-icon"
          pressed = "#{pressed} astryx-component-toggle-button-filled" if member[:filled]
          parts << icon_for(member[:pressed_icon], pressed)
        end
        unless member[:icon_only]
          parts << element_tag(:span, member[:label], class: "astryx-component-toggle-button-label",
                                                      data: { text: member[:label] })
        end
        safe_join(parts)
      end

      def icon_for(name, classes)
        render(Poetry::Ui::Icon::Component.new(name:, class: classes))
      end
    end
  end
end
