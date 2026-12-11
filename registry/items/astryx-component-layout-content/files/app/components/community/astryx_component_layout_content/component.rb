# frozen_string_literal: true

module Community
  module AstryxComponentLayoutContent
    # The main region of an Astryx layout: the part that sits in the
    # layout's content area, fills the row the header and footer leave,
    # pads what it holds and scrolls it. Its padding follows where it sits:
    # an edge with a header, a panel or a footer beside it takes the inner
    # inset, an edge on the layout's boundary the outer one, and an edge
    # beside a header or footer drawn without a rule drops its padding so
    # the two read as one surface. Under a content width it spans the row,
    # so its scrollbar stays at the open edge, and pads what it holds in to
    # the width. It publishes the padding it applies as the container
    # padding, for what bleeds inside it. While it scrolls and its content
    # overflows, a controller makes it a keyboard stop when nothing inside
    # takes focus and, unless the host gave it a role, a group named
    # "Content" or by label:.
    #
    # Adapted from Astryx's LayoutContent (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Layout/LayoutContent.tsx at v0.7.22, its scroll
    # region from packages/core/src/hooks/useScrollRegionProps.ts. The
    # original reads which regions are filled from a React context; here
    # its stylesheet reads them from the nearest layout's data attributes.
    #
    # @example A page whose content scrolls under a header
    #   <%= astryx_component_layout do |layout| %>
    #     <% layout.with_header do %>...<% end %>
    #     <%= astryx_component_layout_content(role: "main", label: "Orders") do %>...<% end %>
    #   <% end %>
    # @example A table reaching the card's edges
    #   <%= astryx_component_layout do %>
    #     <%= astryx_component_layout_content(padding: 0) do %><%= poetry_table { ... } %><% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_layout_content

      # The spacing scale's steps, for padding.
      STEPS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze
      # The scroll region's name while it overflows, unless label: names it.
      REGION_LABEL = "Content"

      AGENT_RULES = [
        "Put the content part straight in an astryx_component_layout's block (the content region); its padding and scroll follow the regions around it.",
        "It pads and scrolls what it holds: never add padding or overflow to its children. padding: 0 lets a table or a muted section reach its edges.",
        "role: \"main\" only for the page's primary content, never in a nested layout; give it label: when the page has another landmark of that role.",
        "scrollable: false lets the page scroll instead (a layout with height: :auto, a sticky child)."
      ].freeze

      use_stimulus do
        on :root, if: :scrolls? do
          controller :"community--astryx-component-layout-content" do
            register
            value :label, from: :region_label
            value :group, from: :group?
            action :morphed, on: :"turbo:morph-element"
          end
        end
      end

      option :padding, :float,
             doc: "The inset on every edge, a step of the spacing scale (0 is edge to edge). Unset, each edge follows the regions around it."
      option :scrollable, :boolean, default: true,
                                    doc: "Scrolls what overflows (overflow: auto); false clips it, for a layout that grows with its content."
      option :label, :string,
             doc: "Names the landmark when role: is given, and the scroll region while it overflows (\"Content\" otherwise)."
      option :role, :string, doc: "A landmark role (main for the page's primary content); kept as given, named only by label:."

      validates :padding, inclusion: { in: STEPS }, allow_nil: true

      part "astryx-component-layout-content", "The region: fills the content area, pads and scrolls what it holds",
           states: {
             "data-padding" => { condition: "padding: is given - the step", values: STEPS.map { _1.to_s.delete_suffix(".0") } },
             "data-scrollable" => "set when scrollable: (the default) - overflow: auto"
           }

      # The region holding the block.
      # @api private
      def call
        element_tag(:div, content || "", **root_attributes)
      end

      # The padding step and whether it scrolls, for the stylesheet; the
      # host's role, and its label when there is a role to name.
      # @api private
      def root_attributes
        super({
          "data-padding" => step(padding)&.to_s,
          "data-scrollable" => ("" if scrollable),
          "role" => role.presence,
          "aria-label" => (label.presence if role.present?)
        }.compact)
      end

      # Whether the controller watches the overflow: only a region that
      # scrolls can overflow.
      def scrolls? = scrollable

      # The name the region takes while it is a group.
      def region_label = label.presence || REGION_LABEL

      # Whether the region becomes a group while it overflows: not when the
      # host gave it a role, which keeps only the host's name.
      def group? = role.blank?

      private

      # The scale's own step for a value (4 for 4.0), nil off the scale.
      def step(value) = STEPS.find { _1 == value }
    end
  end
end
