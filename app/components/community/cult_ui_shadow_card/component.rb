# frozen_string_literal: true

module Community
  module CultUiShadowCard
    # A card with an optional bevel: two black bars along its right and
    # bottom edges that make it look extruded. Layers sit inside it at
    # absolute positions: backdrops and glows behind, vertical text, a
    # footer, and the block as the card's content in flow. The card's
    # size, background and layout are the host's classes (h-105 w-70,
    # bg-card, flex flex-col). card.pixel_gradient draws a grid of colour
    # cells, the original's pastel mesh by default or the colours a host
    # passes in. It is static markup and CSS, with no JavaScript.
    #
    # Adapted from cult-ui's shadow-card (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # original is a set of parts a page nests by hand; this one is one
    # component with slots, and the card's own element is not swappable.
    #
    # @example A card with a backdrop, vertical text and a footer
    #   <%= cult_ui_shadow_card(class: "h-105 w-70") do |card| %>
    #     <% card.with_backdrop(class: "inset-0 bg-linear-to-b from-primary/20 to-card") %>
    #     <% card.with_glow(class: "top-20 left-32 h-20 w-16 rounded-full bg-primary/30 blur-xl") %>
    #     <% card.with_vertical_text(class: "top-1/4 right-6 text-xs text-muted-foreground") { "Built for teams" } %>
    #     <% card.with_footer { "Issue 12" } %>
    #   <% end %>
    #
    # @example A card with a pixel gradient above its text
    #   <%= cult_ui_shadow_card(class: "flex h-105 w-70 flex-col bg-card", bevel_class: "w-1.5") do |card| %>
    #     <div class="h-1/2 overflow-hidden"><%= card.pixel_gradient %></div>
    #     <h2 class="p-5 text-xl font-semibold">A heading</h2>
    #   <% end %>
    #
    # @example A mesh of your own colours
    #   <%= card.pixel_gradient(colors: [%w[#fde68a #fca5a5], %w[#a5b4fc #86efac]], class: "h-32") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_shadow_card

      # What a mesh colour may be written with: names, hex, functions
      # (rgb(), oklch(), color-mix()), numbers, percentages and spaces.
      SAFE_COLOR = %r{\A[A-Za-z0-9#%.,()/\s+-]+\z}
      UNSAFE_COLOR = /url|expression|import|var\(--[^)]*\)\s*;/i

      AGENT_RULES = [
        "Give the card its size and background as classes (class: \"h-105 w-70 bg-card\"); layers are absolute, so " \
        "give each a position (inset-0, top-20 left-6).",
        "with_backdrop and with_glow may be called any number of times, with_vertical_text and with_footer once; " \
        "each takes class: and other attributes, and the block is its content.",
        "card.pixel_gradient(colors:, class:) is called inside the block: colors: is rows of CSS colour strings " \
        "and the default is the pastel mesh. Give it a height through class: or its parent.",
        "bevel: false drops the bevel; bevel_class: lands on both bars (thickness, colour)."
      ].freeze

      renders_many :backdrops,
                   doc: "A layer behind the content (a gradient or an image): class: positions and paints it, other " \
                        "attributes ride onto it, the block is its content.",
                   renders: lambda { |**options, &block|
                     layers << [ :backdrop, options, block ]
                     nil
                   }
      renders_many :glows,
                   doc: "A blurred light on the card (blur-xl, a rounded shape, a colour): class: places and paints " \
                        "it, other attributes ride onto it.",
                   renders: lambda { |**options, &block|
                     layers << [ :glow, options, block ]
                     nil
                   }
      renders_one :vertical_text,
                  doc: "Text set top to bottom and turned half a turn, so it reads upward; class: positions it.",
                  renders: lambda { |**options, &block|
                    @vertical_text = [ :vertical_text, options, block ]
                    nil
                  }
      renders_one :footer,
                  doc: "A row at the bottom-left corner (bottom-6 left-6), its children aligned to the end; class: " \
                       "merges into it.",
                  renders: lambda { |**options, &block|
                    @footer = [ :footer, options, block ]
                    nil
                  }

      option :bevel, :boolean, default: true, doc: "The two bars along the right and bottom edges; false omits them."
      option :bevel_class, :string, doc: "Classes merged onto both bars of the bevel, for thickness (w-2 and h-2 by default) or colour."

      part "cult-ui-shadow-card", "The card: a clipped, rounded box that holds the layers"
      part "cult-ui-shadow-card-backdrop", "A layer behind the content, rendered for each with_backdrop"
      part "cult-ui-shadow-card-glow", "A blurred light, rendered for each with_glow"
      part "cult-ui-shadow-card-vertical-text", "The vertical text, rendered when with_vertical_text is given"
      part "cult-ui-shadow-card-footer", "The row at the bottom-left corner, rendered when with_footer is given"
      part "cult-ui-shadow-card-bevel", "The bevel over the card, aria-hidden; sets --cult-ui-shadow-card-bevel, the bars' colour",
           vars: { "--cult-ui-shadow-card-bevel" => "the colour of both bars (black by default)" }
      part "cult-ui-shadow-card-bevel-side", "The bar along the right edge"
      part "cult-ui-shadow-card-bevel-base", "The bar along the bottom edge"
      part "cult-ui-shadow-card-pixel-gradient", "A grid of colour cells made by card.pixel_gradient"
      part "cult-ui-shadow-card-pixel-row", "One row of the grid"
      part "cult-ui-shadow-card-pixel-cell", "One colour cell"

      # Built before the template reads the layers, so the block's slot
      # calls have all run.
      def layers = @layers ||= []

      # The pixel gradient's grid: a row of cells for each row of colors.
      # Without colors: it is the original's pastel mesh of 10 by 10
      # cells, coloured by the item's stylesheet. Colours a host passes
      # are written into a style block carrying the page's nonce, named
      # for this grid; a colour with anything but colour characters is
      # refused.
      #
      # @param colors [Array<Array<String>>, nil] rows of CSS colour strings
      # @param class [String, nil] classes merged onto the grid
      # @return [ActiveSupport::SafeBuffer] the grid, with its style block when colors: is given
      def pixel_gradient(colors: nil, **options)
        return grid(Array.new(10) { Array.new(10) }, options) if colors.nil?

        rows = Array(colors).map { |row| Array(row).map { |color| safe_color(color) } }
        mesh_id = poetry_instance_id("cult-ui-shadow-card-mesh")
        safe_join([ mesh_style(rows, mesh_id), grid(rows, options, { "data-cult-ui-shadow-card-mesh" => mesh_id }) ])
      end

      private

      def layer(kind, options, block)
        options = options.dup
        attributes = { "class" => css(kind, class: options.delete(:class)) }.merge(options)
        element_tag(:div, (capture(&block) if block), **element_attributes(kind, attributes))
      end

      def bevel_markup
        bars = %i[bevel_side bevel_base].map do |bar|
          element_tag(:div, "", **element_attributes(bar, { "class" => css(bar, class: bevel_class) }))
        end
        element_tag(:div, safe_join(bars), **element_attributes(:bevel, { "aria-hidden" => "true" }))
      end

      def grid(rows, options, extra = {})
        options = options.dup
        cells = rows.map do |row|
          cell_tags = row.map { element_tag(:div, "", **element_attributes(:pixel_cell)) }
          element_tag(:div, safe_join(cell_tags), **element_attributes(:pixel_row))
        end
        element_tag(:div, safe_join(cells),
                    **element_attributes(:pixel_gradient, { "class" => css(:pixel_gradient, class: options.delete(:class)) }.merge(extra, options)))
      end

      def safe_color(color)
        text = color.to_s.strip
        return text if text.match?(SAFE_COLOR) && !text.match?(UNSAFE_COLOR)

        raise ArgumentError, "card.pixel_gradient colors: takes CSS colour strings, not #{text.inspect}"
      end

      def mesh_style(rows, mesh_id)
        scope = "[data-cult-ui-shadow-card-mesh=\"#{mesh_id}\"]"
        sheet = rows.each_with_index.flat_map do |row, i|
          row.each_with_index.map { |color, j| "#{scope} > :nth-child(#{i + 1}) > :nth-child(#{j + 1}) { background-color: #{color}; }" }
        end.join("\n")
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- colours checked by safe_color, the rest numbers
      end

      # The nonce of the page's Content Security Policy: nil where the app
      # sets none, and where the render has no request or session to keep
      # one in.
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
