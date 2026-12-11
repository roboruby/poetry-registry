# frozen_string_literal: true

module Community
  module CultUiTextureOverlay
    # A decorative texture drawn over the box it sits in, from CSS gradients
    # alone: twelve patterns (dots, grid, noise, crosshatch, diagonal,
    # scattered dots, halftone, triangular, chevron, paper grain, horizontal
    # and vertical lines) as black at low alpha. The layer fills its nearest
    # positioned ancestor, takes no pointer events and stays out of the
    # accessibility tree. The texture none draws nothing.
    #
    # Adapted from cult-ui's texture-overlay (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A card with a dotted surface
    #   <div class="bg-card relative h-48 overflow-hidden rounded-lg border">
    #     <%= cult_ui_texture_overlay(texture: :dots) %>
    #     <p class="relative p-6">Content above the texture.</p>
    #   </div>
    class Component < Poetry::Core::Component
      helper :cult_ui_texture_overlay

      TEXTURES = %i[
        dots grid noise crosshatch diagonal scattered_dots halftone triangular
        chevron paper_grain horizontal_lines vertical_lines none
      ].freeze

      AGENT_RULES = [
        "The texture is decoration: it is hidden from assistive technology and never carries meaning.",
        "Put the overlay inside a positioned, overflow-hidden box and lift the content above it with relative.",
        "opacity: is always written on the layer itself, so a class cannot change it: pass opacity: instead."
      ].freeze

      option :texture, :symbol, required: true,
                                doc: "The pattern: dots, grid, noise, crosshatch, diagonal, scattered_dots, halftone, " \
                                     "triangular, chevron, paper_grain, horizontal_lines, vertical_lines or none."
      option :opacity, :float, default: nil, doc: "The layer's opacity from 0 to 1; 1 when left out."

      validates :texture, inclusion: { in: TEXTURES }

      part "cult-ui-texture-overlay", "The decorative layer filling its positioned parent; nothing is drawn for none",
           states: { "data-texture" => { condition: "always - the pattern drawn", values: TEXTURES.map(&:to_s) } }

      # The texture none renders nothing.
      def render? = texture.to_sym != :none

      private

      def texture_name = texture.to_s

      # The opacity as the original prints it: 1, not 1.0.
      def opacity_style
        value = opacity.nil? ? 1 : opacity
        value = value.to_i if value.to_f == value.to_i
        "opacity: #{value}"
      end
    end
  end
end
