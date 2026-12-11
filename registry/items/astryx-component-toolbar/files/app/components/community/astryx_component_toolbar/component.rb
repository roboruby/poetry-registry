# frozen_string_literal: true

module Community
  module AstryxComponentToolbar
    # A toolbar: a role="toolbar" row named by label:, with up to three
    # lanes of the host's content. with_start_content sits at the start,
    # with_end_content at the end, and with_center_content, when given,
    # holds the row's middle while each side lane fits in half of the width
    # it leaves; when the lanes do not fit, the row wraps and the end lane
    # (and the center, when it cannot sit beside the start) moves to a
    # following line. The row sits in an astryx_component_section (8px top
    # and bottom, the section's own inline padding, the variant: and
    # dividers: given), so inside an Astryx card it reaches the card's edges.
    # A ghost button at a lane's outer edge is pulled out by the container's
    # inline padding less 8px, so its glyph lines up with the content below.
    #
    # The row is one Tab stop: its buttons, inputs, links and elements with
    # a tabindex share one tabindex="0", and the arrow keys (Left and Right,
    # or Up and Down with orientation: :vertical) move focus and the stop
    # across the lanes in order and wrap; Home and End go to the ends. A
    # disabled control is passed over, and a row of disabled controls keeps
    # one stop. A text input keeps its arrows until the caret reaches its
    # edge, and a control that takes the arrows itself (a segmented control,
    # an open list) keeps them. On the first keyboard entry a hint below the
    # focused control shows the arrow keys "to navigate" until an arrow,
    # Escape or leaving the row.
    #
    # Adapted from Astryx's Toolbar (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Toolbar/
    # Toolbar.tsx at v0.7.22, its focus order from hooks/useListFocus.ts, its
    # hint from hooks/useKeyboardHint.tsx and hooks/anchoredHint.tsx, and its
    # edge compensation from Layout/edgeCompensation.stylex.ts. The original
    # hands size to the controls inside through a context; here the host
    # passes the matching size: to each control.
    #
    # @example A document's bar: back, a centred title, discard and save
    #   <%= astryx_component_toolbar(label: "Document toolbar", dividers: [:bottom]) do |toolbar| %>
    #     <% toolbar.with_start_content do %>
    #       <%= poetry_button(variant: :ghost, size: :icon, label: "Back") { poetry_icon(name: :"arrow-left") } %>
    #     <% end %>
    #     <% toolbar.with_center_content { tag.h4("Title", class: "text-sm font-semibold") } %>
    #     <% toolbar.with_end_content do %>
    #       <%= poetry_button(variant: :secondary) { "Discard" } %>
    #       <%= poetry_button { "Save" } %>
    #     <% end %>
    #   <% end %>
    # @example A small card header
    #   <%= astryx_component_toolbar(label: "User list actions", size: :sm, dividers: [:bottom]) do |toolbar| %>
    #     <% toolbar.with_start_content { tag.h4("Users", class: "text-sm font-semibold") } %>
    #     <% toolbar.with_end_content do %>
    #       <%= poetry_button(variant: :ghost, size: :"icon-sm", label: "Filter") { poetry_icon(name: :funnel) } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_toolbar

      SIZES = %i[sm md lg].freeze
      ORIENTATIONS = %i[horizontal vertical].freeze
      VARIANTS = Community::AstryxComponentSection::Component::VARIANTS
      # The spacing scale's steps, for the gap.
      STEPS = Community::AstryxComponentSection::Component::STEPS
      # The arrow keys the hint shows, by orientation.
      HINT_KEYS = { horizontal: %w[left right], vertical: %w[up down] }.freeze

      AGENT_RULES = [
        "Put the host's controls in with_start_content, with_center_content and with_end_content; nothing goes in the block itself.",
        "label: names the toolbar for assistive technology and is required.",
        "Pass the toolbar's size to every control in it: sm is Poetry's :sm and :icon-sm buttons, md :default and :icon, lg :lg and :icon-lg.",
        "Secondary actions such as Back go at the start, the primary action such as Save at the end; " \
        "separate the bar from what follows with dividers: [:bottom] or a variant.",
        "Use it for actions inside a card, a table or a panel; an application's header is astryx_component_top_nav."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-toolbar" do
            register
            value :orientation, from: :orientation_name
            action :keydown, on: :keydown
            action :enter, on: :focusin
            action :leave, on: :focusout
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :hint do
          controller(:"community--astryx-component-toolbar") { target :hint }
        end
      end

      renders_one :start_content, doc: "At the start (left in a left-to-right page): Back, a title, a segmented control."
      renders_one :center_content,
                  doc: "At the middle while each side lane fits half the width it leaves; switches to the three-lane layout."
      renders_one :end_content, doc: "At the end (right in a left-to-right page): the primary action, a selector, a menu."

      option :label, :string, required: true, doc: "The toolbar's accessible name (aria-label), never shown."
      option :size, :symbol, default: :md, doc: "sm, md or lg: the size the host gives each control (28, 32, 36px)."
      option :gap, :float, default: 1, doc: "The gap between the lanes and between the controls in each: a step of the spacing scale."
      option :orientation, :symbol, default: :horizontal,
                                    doc: "horizontal moves with Left and Right; vertical stacks a two-lane bar and moves with Up and Down."
      option :variant, :symbol, default: :transparent, doc: "The section's fill: transparent, section (the background) or muted."
      option :dividers, ActiveModel::Type::Value.new, default: [],
                                                       doc: "The sides that draw a 1px rule: any of top, bottom, start, end."

      validates :size, inclusion: { in: SIZES }
      validates :orientation, inclusion: { in: ORIENTATIONS }
      validates :variant, inclusion: { in: VARIANTS }
      validates :gap, inclusion: { in: STEPS }

      part "astryx-component-toolbar", "The role=toolbar row inside the section, named by label:",
           states: {
             "data-layout" => { condition: "always: three with center content, else two", values: %w[two three] },
             "data-size" => { condition: "always", values: SIZES.map(&:to_s) },
             "data-orientation" => { condition: "always", values: ORIENTATIONS.map(&:to_s) }
           }
      part "astryx-component-toolbar-start", "The start lane", states: { "data-alone" => "set when it is the row's only lane" }
      part "astryx-component-toolbar-center", "The center lane, present with center content"
      part "astryx-component-toolbar-end", "The end lane", states: { "data-alone" => "set when it is the row's only lane" }
      part "astryx-component-toolbar-hint", "The arrow-key hint, a manual popover shown below the focused control on keyboard entry"
      part "astryx-component-toolbar-hint-keys", "The hint's row of arrow keys"
      part "astryx-component-toolbar-hint-label", "The hint's words, \"to navigate\""

      # Runs the block, which fills the lanes, and refuses loose content.
      # @api private
      def before_render
        return if content.blank?

        raise ArgumentError, "astryx_component_toolbar puts content in with_start_content, with_center_content or with_end_content"
      end

      # The section, holding the row: its lanes, then the hint.
      # @api private
      def call
        section = Community::AstryxComponentSection::Component.new(variant:, dividers: Array(dividers), padding_block: 2)
        render(section) { element_tag(:div, safe_join([ *lanes, hint ]), **root_attributes) }
      end

      # The row's role, name, orientation and layout.
      def root_attributes
        super("role" => "toolbar", "aria-label" => label, "aria-orientation" => orientation.to_s,
              "data-layout" => center_content? ? "three" : "two", "data-size" => size.to_s, "data-orientation" => orientation.to_s)
      end

      # The row's classes: the dictionary's, then the gap's step.
      def css(element = nil, **options)
        element ? super : classnames(super, Style::GAP.fetch(STEPS.find { _1 == gap }))
      end

      # The orientation as the controller reads it.
      # @api private
      def orientation_name = orientation.to_s

      private

      # Three lanes with center content, every one rendered so the side
      # lanes share the width; else the lanes that have content.
      def lanes
        return [ lane(:start, start_content), lane(:center, center_content), lane(:end, end_content) ] if center_content?

        present = [ (:start if start_content?), (:end if end_content?) ].compact
        present.map { |name| lane(name, public_send(:"#{name}_content"), alone: present.one?) }
      end

      def lane(name, body, alone: false)
        element_tag(:div, body.to_s, **element_attributes(name, { "data-alone" => ("true" if alone) }.compact))
      end

      # The hint: the arrow keys and "to navigate", hidden from assistive
      # technology, in a manual popover the controller opens.
      def hint
        keys = HINT_KEYS.fetch(orientation).map { render(Community::AstryxComponentKbd::Component.new(keys: _1)) }
        body = element_tag(:span, safe_join([ element_tag(:span, safe_join(keys), **element_attributes(:hint_keys)),
                                               element_tag(:span, hint_text, **element_attributes(:hint_label)) ]),
                           "aria-hidden" => "true")
        element_tag(:div, body, **element_attributes(:hint, { "popover" => "manual", "role" => "none" }))
      end

      def hint_text = t("community.astryx_component_toolbar.to_navigate", default: "to navigate")
    end
  end
end
