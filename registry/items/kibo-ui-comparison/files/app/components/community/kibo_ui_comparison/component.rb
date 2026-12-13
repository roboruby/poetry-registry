# frozen_string_literal: true

module Community
  module KiboUiComparison
    # A frame holding two layers of any content, split by a handle at a
    # position from 0 to 100 percent. The server renders the split at
    # position: (50 by default). In the :drag mode, pressing on the frame
    # and moving drags the handle (pressing alone does not jump); in the
    # :hover mode the handle follows the mouse without pressing. The
    # frame is a keyboard slider too: the arrow keys move it by one (Shift
    # by ten), Page Up and Down by ten, Home and End to the ends. A
    # person's move dispatches community--kibo-ui-comparison:change with
    # { value }; a drag dispatches :drag-start and :drag-end. While
    # dragging the frame carries data-dragging.
    #
    # The layers are clipped as in the original: the "left" item is shown
    # to the right of the handle and the "right" item to its left.
    #
    # Adapted from Kibo UI's comparison (MIT, Copyright (c) 2023 — Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original's
    # Comparison, ComparisonItem and ComparisonHandle are one component
    # here, the items and the handle its slots.
    #
    # @example A before and after, dragged
    #   <%= kibo_ui_comparison(class: "aspect-video rounded-lg border") do |comparison| %>
    #     <% comparison.with_left_item { image_tag(after_url, class: "size-full object-cover") } %>
    #     <% comparison.with_right_item { image_tag(before_url, class: "size-full object-cover") } %>
    #   <% end %>
    # @example Followed by the mouse
    #   <%= kibo_ui_comparison(mode: :hover, class: "aspect-video") do |comparison| %>
    #     <% comparison.with_left_item { "Shown right of the handle" } %>
    #     <% comparison.with_right_item { "Shown left of the handle" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_comparison

      MODES = %i[drag hover].freeze

      AGENT_RULES = [
        "with_left_item is clipped from the handle to the right edge and with_right_item from the left edge to the handle: " \
        "the left item shows on the right of the handle, as in the original.",
        "The frame has no height of its own: pass class: with an aspect or a height.",
        "Listen for community--kibo-ui-comparison:change (detail { value }), :drag-start and :drag-end.",
        "with_handle replaces the default grip; position the content inside it, it is centred on the split."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--kibo-ui-comparison" do
            register
            value :position, from: :start_position
            value :mode, from: :mode_token
            action :start, on: :pointerdown
            action :move, on: :pointermove
            action :stop, on: :pointerup
            action :stop, on: :pointercancel
            action :stop, on: :pointerleave
            action :key, on: :keydown
          end
        end
      end

      renders_one :left_item, doc: "A layer clipped from the handle to the right edge: any content, filling the frame."
      renders_one :right_item, doc: "A layer clipped from the left edge to the handle: any content, filling the frame."
      renders_one :handle, doc: "Replaces the default handle's content, centred on the split in a 40px wide full-height box."

      option :mode, :symbol, default: :drag, doc: "drag moves the handle while pressing and moving; hover follows the mouse."
      option :position, :float, default: 50, doc: "Where the handle starts, 0 to 100 percent from the left."
      option :label, :string, doc: "The slider's accessible name; defaults to Comparison slider."

      validates :mode, inclusion: { in: MODES }

      part "kibo-ui-comparison", "The frame: a slider holding both items and the handle",
           states: {
             "data-mode" => { condition: "always", values: %w[drag hover] },
             "data-dragging" => "set while a drag is in progress"
           },
           vars: { "--kibo-ui-comparison-position" => "the handle's position, a percentage from the left" }
      part "kibo-ui-comparison-left", "The left item, clipped from the handle to the right edge"
      part "kibo-ui-comparison-right", "The right item, clipped from the left edge to the handle"
      part "kibo-ui-comparison-handle", "The 40px wide full-height box centred on the split"

      def start_position = position.to_f.clamp(0, 100).round(2)

      def mode_token = mode.to_s

      def drag? = mode.to_s == "drag"

      def slider_label = label.presence || t("community.kibo_ui_comparison.label", default: "Comparison slider")

      def handle_classes = classnames(css(:handle), (css(:handle_drag) if drag?))

      def root_attributes
        super("data-mode" => mode_token, "role" => "slider", "tabindex" => 0, "aria-label" => slider_label,
              "aria-valuemin" => 0, "aria-valuemax" => 100, "aria-valuenow" => start_position.round,
              "style" => "--kibo-ui-comparison-position: #{start_position}%")
      end
    end
  end
end
