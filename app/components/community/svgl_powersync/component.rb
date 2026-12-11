# frozen_string_literal: true

module Community
  module SvglPowersync
    # The PowerSync logo and wordmark as inline SVG; the wordmark is drawn for
    # light and dark backgrounds, following the page's colour scheme. It is an
    # image named by label:, or hidden from assistive technology with
    # decorative: true.
    #
    # Adapted from svgl's powersync (MIT, Copyright (c) 2022 Pablo Hdez),
    # https://github.com/pheralb/svgl.
    #
    # Its colours are those of svgl.app's static files, whose stylesheets the
    # registry's component lost:
    # https://svgl.app/library/powersync-wordmark-light.svg,
    # https://svgl.app/library/powersync-wordmark-dark.svg.
    #
    # @example Beside its name, at 24 px
    #   <%= svgl_powersync(size: 24, decorative: true) %> PowerSync
    # @example The wordmark
    #   <%= svgl_powersync(wordmark: true) %>
    class Component < Poetry::Core::Component
      helper :svgl_powersync

      AGENT_RULES = [
        "size: is the height in px; the width follows the logo's proportions.",
        "It is an image named by label:; pass decorative: true when the logo sits beside its own name."
      ].freeze

      SCHEME_CLASSES = { "light" => "dark:hidden", "dark" => "hidden dark:block" }.freeze

      option :size, :integer, default: 40, doc: "Height in px; the width follows the logo's proportions."
      option :wordmark, :boolean, default: false, doc: "Draw the wordmark instead of the logo."
      option :theme, :symbol, default: :auto,
                              doc: ":auto draws the light-background drawing, and the dark-background one under " \
                                   "the dark class; :light or :dark always draws that one."
      option :label, :string, default: "PowerSync", doc: "The accessible name."
      option :decorative, :boolean, default: false,
                                    doc: "Hidden from assistive technology, for a logo beside its own name."

      part "svgl-powersync", "The inline root: an image named by label:"
      part "svgl-powersync-logo", "The logo, one drawing for light and dark backgrounds"
      part "svgl-powersync-wordmark-light", "The wordmark drawn for a light background"
      part "svgl-powersync-wordmark-dark", "The wordmark drawn for a dark background"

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

      # The prefix of every id in the drawings, one per instance. Asked for
      # once: poetry_instance_id answers a new id on every call, and each id
      # and what names it must agree. The light and dark drawings' ids differ
      # too: a reference into the hidden drawing does not apply.
      def uid = @uid ||= poetry_instance_id("svgl-powersync")
    end
  end
end
