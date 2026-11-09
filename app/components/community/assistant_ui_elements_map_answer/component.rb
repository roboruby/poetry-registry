# frozen_string_literal: true

module Community
  module AssistantUiElementsMapAnswer
    # A small schematic map: pins placed by percent over a faint grid, an
    # optional dashed route through them in order, and a list of the places
    # beneath. With selectable: the pins and rows are buttons; a click marks
    # the place at once and the root dispatches a select event with its id.
    # Without it the pins are images and the rows plain text.
    #
    # Adapted from @assistant-ui/elements-map-answer (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_map_answer(pins: pins, active_id: "cafe", route: true, selectable: true) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_map_answer

      CONTROLLER = :"community--assistant-ui-elements-map-answer"
      SURFACES = Community::AssistantUiElementsSurfacesHelper
      HORIZONTAL = [ 18, 42, 66, 88 ].freeze
      VERTICAL = [ 22, 50, 74 ].freeze

      option :pins, ActiveModel::Type::Value.new, default: [], doc: "[{id:, label:, detail:, x:, y:}], x and y 0 to 100."
      option :active_id, :string, doc: "The id of the marked place."
      option :route, :boolean, default: false, doc: "Draw a dashed line through the pins in order."
      option :selectable, :boolean, default: false, doc: "Pins and rows are buttons that mark a place and dispatch select."

      part "assistant-ui-elements-map-answer", "The card",
           states: { "data-selectable" => { condition: "pins and rows are buttons", values: %w[true false] } }
      part "assistant-ui-elements-map-answer-map", "The map box"
      part "assistant-ui-elements-map-answer-grid-line", "A grid line"
      part "assistant-ui-elements-map-answer-route", "The dashed route"
      part "assistant-ui-elements-map-answer-pin", "A pin",
           states: { "data-active" => { condition: "the pin is the marked place", values: %w[true false] } }
      part "assistant-ui-elements-map-answer-pin-dot", "A pin's dot"
      part "assistant-ui-elements-map-answer-list", "The list of places"
      part "assistant-ui-elements-map-answer-row", "A place",
           states: { "data-active" => { condition: "the row is the marked place", values: %w[true false] } }
      part "assistant-ui-elements-map-answer-label", "A place's name"
      part "assistant-ui-elements-map-answer-detail", "A place's detail"

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register if: :selectable
            value :active_id, from: :active_id_string, if: :selectable
            action :morphed, on: "turbo:morph-element", if: :selectable
          end
        end
      end

      private

      def items
        Array(pins).map do |pin|
          h = pin.to_h.transform_keys(&:to_sym)
          { id: h[:id].to_s, label: h[:label].to_s, detail: h[:detail].to_s, x: h[:x], y: h[:y], active: h[:id].to_s == active_id.to_s }
        end
      end

      def active_id_string = active_id.to_s

      def route? = route && items.size > 1

      def route_points = items.map { |i| "#{i[:x]},#{i[:y]}" }.join(" ")

      def position(item) = "left: #{item[:x]}%; top: #{item[:y]}%"

      def action_data = { action: "click->#{CONTROLLER}#pick" }

      def pin_attributes(item)
        { class: css(:pin), style: position(item), "aria-label": item[:label], "aria-current": (item[:active] ? "true" : nil),
          data: { slot: "assistant-ui-elements-map-answer-pin", pin_id: item[:id], active: item[:active].to_s } }
      end

      def row_attributes(item)
        { class: class_names(css(:row), selectable && css(:row_button)), "aria-current": (item[:active] ? "true" : nil),
          data: { slot: "assistant-ui-elements-map-answer-row", pin_id: item[:id], active: item[:active].to_s } }
      end

      def mono_class = SURFACES::MONO
    end
  end
end
