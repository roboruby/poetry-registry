# frozen_string_literal: true

module Community
  module SvglMicrosoftClipchamp
    # The Microsoft Clipchamp logo as inline SVG, one drawing for light and dark
    # backgrounds. It is an image named by label:, or hidden from assistive
    # technology with decorative: true.
    #
    # Adapted from svgl's microsoft-clipchamp (MIT, Copyright (c) 2022 Pablo
    # Hdez), https://github.com/pheralb/svgl.
    #
    # Its colours are those of svgl.app's static file, whose stylesheet the
    # registry's component lost:
    # https://svgl.app/library/microsoft-clipchamp.svg.
    #
    # @example Beside its name, at 24 px
    #   <%= svgl_microsoft_clipchamp(size: 24, decorative: true) %> Microsoft Clipchamp
    class Component < Poetry::Core::Component
      helper :svgl_microsoft_clipchamp

      AGENT_RULES = [
        "size: is the height in px; the width follows the logo's proportions.",
        "It is an image named by label:; pass decorative: true when the logo sits beside its own name."
      ].freeze

      option :size, :integer, default: 40, doc: "Height in px; the width follows the logo's proportions."
      option :label, :string, default: "Microsoft Clipchamp", doc: "The accessible name."
      option :decorative, :boolean, default: false,
                                    doc: "Hidden from assistive technology, for a logo beside its own name."

      part "svgl-microsoft-clipchamp", "The inline root: an image named by label:"
      part "svgl-microsoft-clipchamp-logo", "The logo, one drawing for light and dark backgrounds"

      private

      def root_attributes
        # An image named by label:, or hidden when decorative.
        super(decorative ? { "aria-hidden" => "true" } : { "role" => "img", "aria-label" => label })
      end

      # The width for the height asked for, in the viewBox's proportions.
      def width_for(width, height) = (size * width.to_f / height).round(2)

      # The prefix of every id in the drawings, one per instance. Asked for
      # once: poetry_instance_id answers a new id on every call, and each id
      # and what names it must agree. The light and dark drawings' ids differ
      # too: a reference into the hidden drawing does not apply.
      def uid = @uid ||= poetry_instance_id("svgl-microsoft-clipchamp")
    end
  end
end
