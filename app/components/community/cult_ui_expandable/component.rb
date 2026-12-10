# frozen_string_literal: true

module Community
  module CultUiExpandable
    # A card that springs open to show more. A click anywhere on the card,
    # or Enter or Space on its toggle, flips it between collapsed and
    # expanded: the card's box springs between collapsed_size: and
    # expanded_size: (stiffness 200, damping 20), and each region the
    # block marks with expandable.region opens from no height to its own
    # on the same spring while its content enters with the region's preset
    # (a fade, a 20 px slide, a scale, a turn or a blur over 0.3 s), or,
    # with stagger:, child after child. The block lays the card out with
    # card_header, card_content and card_footer; anything inside follows
    # the state through the root's data-state, so a Tailwind
    # group-data-[state=expanded]/cult-ui-expandable: class shows, hides or
    # resizes it. The server renders the state it is given; the controller
    # flips data-state and aria-expanded, and with hover_to_expand: opens
    # the card while the pointer or focus is in it. Reduced motion changes
    # it at once.
    #
    # The toggle is a real button laid over the card's frame, behind its
    # content, so a control inside the card is never inside a control: a
    # click on a button, a link or another focusable element in the card
    # is that control's and leaves the card as it is.
    #
    # Adapted from cult-ui's expandable (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version is a context provider with Trigger, Card, Content and card
    # parts and a render prop for the state; here the root is the provider,
    # trigger and card in one, the parts are methods the block calls, the
    # state is data-state, and onExpandStart and onCollapseStart become the
    # expand and collapse events.
    #
    # @example A meeting card that opens onto its details
    #   <%= cult_ui_expandable(expand_direction: :both, label: "Design Sync",
    #                          collapsed_size: { width: 320, height: 240 },
    #                          expanded_size: { width: 420, height: 480 }) do |expandable| %>
    #     <%= expandable.card_header do %>
    #       <h3 class="text-xl font-semibold">Design Sync</h3>
    #     <% end %>
    #     <%= expandable.card_content do %>
    #       <p class="text-muted-foreground text-sm">1:30PM to 2:30PM</p>
    #       <%= expandable.region(preset: :blur_md) do %>
    #         <p class="text-muted-foreground text-sm">Conference Room A</p>
    #       <% end %>
    #     <% end %>
    #     <%= expandable.region(preset: :slide_up) do %>
    #       <%= expandable.card_footer { "Weekly" } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_expandable

      CONTROLLER = :"community--cult-ui-expandable"
      DIRECTIONS = %i[vertical horizontal both].freeze
      # How a region's content enters and leaves, by the name data-preset carries.
      PRESETS = %w[fade slide-up slide-down slide-left slide-right scale rotate blur-sm blur-md blur-lg].freeze
      COLLAPSED_SIZE = { width: 320, height: 211 }.freeze
      EXPANDED_SIZE = { width: 480, height: nil }.freeze
      # A height left out follows the card's content, measured by the controller.
      MEASURED = "var(--cult-ui-expandable-measured-height, auto)"

      AGENT_RULES = [
        "Lay the card out in the block with expandable.card_header, expandable.card_content and " \
        "expandable.card_footer (each takes class: and a block).",
        "expandable.region(preset:, stagger:, stagger_children:, keep_mounted:) wraps what shows only while " \
        "expanded; presets are fade, slide_up, slide_down, slide_left, slide_right, scale, rotate, blur_sm, " \
        "blur_md, blur_lg. A footer that shows only expanded sits inside a region.",
        "Anything else that changes with the state reads the root's data-state with a Tailwind " \
        "group-data-[state=expanded]/cult-ui-expandable: (or =collapsed) class; never a script of its own.",
        "collapsed_size: and expanded_size: are { width:, height: } in px; a height left out follows the " \
        "content. expand_direction: :vertical keeps the collapsed width, :horizontal the collapsed height.",
        "label: names the toggle; give each card on a page its own. Controls inside the card act alone and " \
        "never toggle it."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :expanded
            value :hover_to_expand
            value :expand_delay
            value :collapse_delay
            value :measure, from: :measured?, if: -> { measured? }
          end
        end
        on :card do
          controller CONTROLLER do
            target :card
            action :toggle, on: :click
            action :enter, on: :mouseenter
            action :leave, on: :mouseleave
            action :enter, on: :focusin
            action :leave, on: :focusout
          end
        end
        on :toggle do
          controller(CONTROLLER) { target :toggle }
        end
        on :body do
          controller(CONTROLLER) { target :body }
        end
        on :region do
          controller(CONTROLLER) { target :region }
        end
      end

      option :expanded, :boolean, default: false, doc: "Renders the card expanded."
      option :expand_direction, :symbol, default: :vertical,
                                         doc: "Which way the box springs: vertical keeps the collapsed width, " \
                                              "horizontal the collapsed height, both springs both."
      option :collapsed_size, ActiveModel::Type::Value.new, default: COLLAPSED_SIZE,
                                                            doc: "The box while collapsed, { width:, height: } in px; " \
                                                                 "a height left out follows the content."
      option :expanded_size, ActiveModel::Type::Value.new, default: EXPANDED_SIZE,
                                                           doc: "The box while expanded, { width:, height: } in px; " \
                                                                "a height left out follows the content."
      option :hover_to_expand, :boolean, default: false,
                                         doc: "Expands while the pointer or focus is in the card and collapses " \
                                              "when it leaves; a click still toggles."
      option :expand_delay, :integer, default: 0, doc: "With hover_to_expand:, milliseconds before it expands."
      option :collapse_delay, :integer, default: 0, doc: "With hover_to_expand:, milliseconds before it collapses."
      option :label, :string, doc: "The toggle's accessible name; \"Toggle expand\" when blank."

      validates :expand_direction, inclusion: { in: DIRECTIONS }
      validates :expand_delay, :collapse_delay, numericality: { greater_than_or_equal_to: 0 }

      requires_content "the card: card_header, card_content, card_footer and regions"

      part "cult-ui-expandable", "The root: a group named cult-ui-expandable that anything inside can style on",
           states: { "data-state" => { condition: "always", values: %w[collapsed expanded] } }
      part "cult-ui-expandable-card", "The box that springs between the two sizes; a click on it toggles",
           states: { "data-state" => { condition: "always", values: %w[collapsed expanded] } },
           vars: { "--cult-ui-expandable-collapsed-width" => "the box's width while collapsed",
                   "--cult-ui-expandable-collapsed-height" => "the box's height while collapsed",
                   "--cult-ui-expandable-expanded-width" => "the box's width while expanded",
                   "--cult-ui-expandable-expanded-height" => "the box's height while expanded",
                   "--cult-ui-expandable-measured-height" => "the content's height, written by the controller " \
                                                             "when a height is left out" }
      part "cult-ui-expandable-frame", "The rounded frame centred in the box, narrower by a margin"
      part "cult-ui-expandable-toggle", "The real button under the frame's content: aria-expanded, Enter and " \
                                        "Space; its focus ring rounds the frame"
      part "cult-ui-expandable-band", "The shadowed band round the surface"
      part "cult-ui-expandable-surface", "The card's surface, bg-card (bg-muted in dark)"
      part "cult-ui-expandable-clip", "Clips the content to the surface"
      part "cult-ui-expandable-body", "The block: a column of the card's parts, measured when a height is left out"
      part "cult-ui-expandable-header", "card_header: the padded top of the card"
      part "cult-ui-expandable-header-row", "The header's row, its children spread to the ends"
      part "cult-ui-expandable-content", "card_content: the card's main part, growing to fill it"
      part "cult-ui-expandable-footer", "card_footer: the bottom row"
      part "cult-ui-expandable-region", "region: opens from no height to its content's on the card's spring " \
                                        "and is hidden while collapsed",
           states: { "data-state" => { condition: "always", values: %w[collapsed expanded] },
                     "data-preset" => { condition: "preset:", values: PRESETS },
                     "data-stagger" => "present with stagger:", "data-keep-mounted" => "present with keep_mounted:",
                     "data-cult-ui-expandable-toggled" => "present once the controller has toggled the card" },
           vars: { "--cult-ui-expandable-stagger" => "with stagger:, the delay between children" }
      part "cult-ui-expandable-region-content", "The region's content: it enters with the preset, or each child " \
                                                "in turn with stagger:"

      # Checks the two sizes.
      # @api private
      def before_render
        ensure_content!
        { collapsed_size: collapsed_size, expanded_size: expanded_size }.each do |name, given|
          raise ArgumentError, "#{name}: takes { width:, height: }" unless given.respond_to?(:to_h)

          lengths = dimensions(given).values.compact
          next if lengths.all? { |number| number.is_a?(Numeric) && !number.negative? }

          raise ArgumentError, "#{name}: width and height are px numbers of 0 or more"
        end
      end

      # The root: the state anything inside styles on.
      def root_attributes
        super("data-state" => state)
      end

      # The padded top of the card; its children sit in a row spread to the
      # ends, as the header's own row.
      #
      # @param attributes [Hash] the header's own attributes (class: merges)
      # @return [ActiveSupport::SafeBuffer] the header
      def card_header(**attributes, &block)
        row = element_tag(:div, block ? helpers.capture(&block) : "", **element_attributes(:header_row))
        element_tag(:div, row, **part_attributes(:header, attributes))
      end

      # The card's main part, padded at the sides and the bottom, growing to
      # fill the card.
      #
      # @param attributes [Hash] the part's own attributes (class: merges)
      # @return [ActiveSupport::SafeBuffer] the content part
      def card_content(**attributes, &block)
        element_tag(:div, block ? helpers.capture(&block) : "", **part_attributes(:content, attributes))
      end

      # The bottom row. Put it inside a region for a footer that shows only
      # while the card is expanded.
      #
      # @param attributes [Hash] the footer's own attributes (class: merges)
      # @return [ActiveSupport::SafeBuffer] the footer
      def card_footer(**attributes, &block)
        element_tag(:div, block ? helpers.capture(&block) : "", **part_attributes(:footer, attributes))
      end

      # What shows only while the card is expanded. It opens from no height
      # to its content's on the card's spring and closes the same way, and
      # is hidden from everyone while collapsed. With preset: its content
      # comes in that way over 0.3 s and goes out the same way; with
      # stagger: each of its top-level children rises 20 px into view in
      # turn, stagger_children: seconds apart. keep_mounted: keeps the
      # content laid out as it is while collapsed: the region still opens
      # and closes, and neither the preset nor the stagger plays.
      #
      # @param preset [Symbol, String, nil] fade, slide_up, slide_down, slide_left, slide_right, scale,
      #   rotate, blur_sm, blur_md or blur_lg; nil for none
      # @param stagger [Boolean] whether the children come in one after another
      # @param stagger_children [Numeric] seconds between the children, with stagger:
      # @param keep_mounted [Boolean] whether the content stays as it is while collapsed
      # @param attributes [Hash] the region's own attributes (class: merges)
      # @return [ActiveSupport::SafeBuffer] the region
      def region(preset: nil, stagger: false, stagger_children: 0.1, keep_mounted: false, **attributes, &block)
        name = preset&.to_s&.tr("_", "-")
        raise ArgumentError, "region preset: is one of #{PRESETS.join(", ")}" unless name.nil? || PRESETS.include?(name)
        raise ArgumentError, "region stagger_children: is seconds of 0 or more" unless stagger_children.is_a?(Numeric) && !stagger_children.negative?

        own = { "data-state" => state, "data-preset" => name, "data-stagger" => (stagger ? "" : nil),
                "data-keep-mounted" => (keep_mounted ? "" : nil),
                "style" => ("--cult-ui-expandable-stagger: #{stagger_children}s" if stagger) }.compact
        inner = element_tag(:div, block ? helpers.capture(&block) : "", **element_attributes(:region_content))
        element_tag(:div, inner, **part_attributes(:region, attributes, own))
      end

      # The box: its two sizes as custom properties and its state.
      # @api private
      def card_attributes
        element_attributes(:card, { "data-state" => state, "style" => size_style })
      end

      # The toggle: a real button over the frame, named by label:.
      # @api private
      def toggle_attributes
        element_attributes(:toggle, { "type" => "button", "aria-expanded" => expanded.to_s, "aria-controls" => body_id,
                                      "aria-label" => label.presence || t("community.cult_ui_expandable.toggle", default: "Toggle expand") })
      end

      # The block's column, which the toggle controls.
      # @api private
      def body_attributes
        element_attributes(:body, { "id" => body_id })
      end

      # Whether a height follows the content, so the controller measures it.
      # @api private
      def measured? = [ size_values[:collapsed_height], size_values[:expanded_height] ].include?(MEASURED)

      private

      def state = expanded ? "expanded" : "collapsed"
      def body_id = @body_id ||= "#{poetry_instance_id("cult-ui-expandable")}-body"

      def dimensions(given) = given.to_h.transform_keys(&:to_sym).slice(:width, :height)

      # The box's four lengths. vertical keeps the collapsed width in both
      # states and horizontal the collapsed height, each as given (left out,
      # the box takes its own); the side that springs takes the content's
      # height where a height is left out. A width left out fills what the
      # card is given.
      def size_values
        @size_values ||= begin
          collapsed = dimensions(collapsed_size)
          open = dimensions(expanded_size)
          widths = [ length(collapsed[:width]) || "auto", length(open[:width]) || "auto" ]
          heights = [ length(collapsed[:height]) || MEASURED, length(open[:height]) || MEASURED ]
          case expand_direction.to_sym
          when :vertical then widths = [ widths.first ] * 2
          when :horizontal then heights = [ length(collapsed[:height]) || "auto" ] * 2
          end
          { collapsed_width: widths.first, collapsed_height: heights.first,
            expanded_width: widths.last, expanded_height: heights.last }
        end
      end

      def length(number) = number.nil? ? nil : "#{number.to_s.delete_suffix(".0")}px"

      def size_style
        size_values.map { |key, value| "--cult-ui-expandable-#{key.to_s.tr("_", "-")}: #{value}" }.join("; ")
      end

      # A part's attributes with the caller's merged in: its class joins the
      # part's, its style follows the part's own.
      def part_attributes(part, attributes, own = {})
        attributes = attributes.transform_keys(&:to_s)
        given = attributes.delete("class")
        style = [ own["style"], attributes.delete("style") ].compact_blank.join("; ").presence
        element_attributes(part, own.merge("class" => classnames(css(part), given), "style" => style).compact.merge(attributes))
      end
    end
  end
end
