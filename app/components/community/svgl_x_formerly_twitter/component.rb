# frozen_string_literal: true

module Community
  module SvglXFormerlyTwitter
    # The X (formerly Twitter) logo, drawn for light and dark backgrounds,
    # following the page's colour scheme. It is an image named by label:, or
    # hidden from assistive technology with decorative: true.
    #
    # Adapted from svgl's x-formerly-twitter (MIT, Copyright (c) 2022 Pablo
    # Hdez), https://github.com/pheralb/svgl.
    #
    # @example Beside its name, at 24 px
    #   <%= svgl_x_formerly_twitter(size: 24, decorative: true) %> X (formerly Twitter)
    class Component < Poetry::Core::Component
      helper :svgl_x_formerly_twitter

      AGENT_RULES = [
        "size: is the height in px; the width follows the logo's proportions.",
        "It is an image named by label:; pass decorative: true when the logo sits beside its own name."
      ].freeze

      SCHEME_CLASSES = { "light" => "dark:hidden", "dark" => "hidden dark:block" }.freeze

      option :size, :integer, default: 40, doc: "Height in px; the width follows the logo's proportions."
      option :theme, :symbol, default: :auto,
                              doc: ":auto draws the light-background drawing, and the dark-background one under " \
                                   "the dark class; :light or :dark always draws that one."
      option :label, :string, default: "X (formerly Twitter)", doc: "The accessible name."
      option :decorative, :boolean, default: false,
                                    doc: "Hidden from assistive technology, for a logo beside its own name."

      part "svgl-x-formerly-twitter", "The inline root: an image named by label:"
      part "svgl-x-formerly-twitter-logo-light", "The logo drawn for a light background"
      part "svgl-x-formerly-twitter-logo-dark", "The logo drawn for a dark background"

      private

      def root_attributes
        # An image named by label:, or hidden when decorative.
        super(decorative ? { "aria-hidden" => "true" } : { "role" => "img", "aria-label" => label })
      end

      # The scheme asked for, or nil while the drawing follows the page.
      def forced_theme = %w[light dark].find { _1 == theme.to_s }

      # Whether the drawing for this background is drawn.
      def drawn?(scheme) = forced_theme.nil? || forced_theme == scheme

      # A drawing's classes: it shrinks with its container and, while it
      # follows the page, hides in the other scheme.
      def svg_class(scheme) = [ "h-auto max-w-full", (SCHEME_CLASSES[scheme] unless forced_theme) ].compact.join(" ")

      # The width for the height asked for, in the viewBox's proportions.
      def width_for(width, height) = (size * width.to_f / height).round(2)
    end
  end
end
