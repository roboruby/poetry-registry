# frozen_string_literal: true

module Community
  module CultUiDistortedGlass
    # A band of frosted glass that warps whatever scrolls beneath it: a layer
    # of fine white dots under an SVG filter, fractal noise that displaces
    # the dots, so the band reads as rippled glass. The layer is decoration
    # that lets pointer events through. Like the original, the band is
    # hidden below 1280 px (xl) and shows from there up; pass a class such as
    # "block" to show it at every width, and a height and width such as
    # "h-48 w-full" to size it.
    #
    # Adapted from cult-ui's distorted-glass (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The filter's
    # id is one per instance, so two bands on a page never share a filter;
    # a <style> block built from that id and carrying the page's Content
    # Security Policy nonce points the glass at it.
    #
    # @example A header band over scrolling content
    #   <%= cult_ui_distorted_glass(class: "absolute inset-x-0 top-0 block h-48 w-full") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_distorted_glass

      AGENT_RULES = [
        "Decoration over content that scrolls beneath it: place it with class: (absolute inset-x-0 top-0, a height " \
        "such as h-48); it ignores the pointer, so what is under it stays usable.",
        "It is hidden below 1280 px by default, as the original is; add block to class: to show it at every width."
      ].freeze

      part "cult-ui-distorted-glass", "The band's box, hidden below 1280 px; its size and place come from class:"
      part "cult-ui-distorted-glass-layer", "The rounded, bordered layer over the box that lets the pointer through"
      part "cult-ui-distorted-glass-glass", "The white dotted glass the noise filter displaces"
      part "cult-ui-distorted-glass-filter", "The hidden SVG that holds the noise filter"

      def call
        element_tag(:div, **root_attributes) do
          safe_join([ layer, filter_svg, filter_style ])
        end
      end

      private

      def layer
        element_tag(:div, **element_attributes(:layer)) do
          element_tag(:div, "", **element_attributes(:glass, { "id" => glass_id }))
        end
      end

      # The original's filter: fractal noise at 0.12 with one octave moves
      # each pixel by up to 30 px along the noise's red and green.
      def filter_svg
        tag.svg(**element_attributes(:filter, { "aria-hidden" => "true", "focusable" => "false" })) do
          tag.defs do
            tag.filter(id: filter_id) do
              safe_join([
                tag.feTurbulence(type: "fractalNoise", baseFrequency: "0.12 0.12", numOctaves: "1", result: "warp"),
                tag.feDisplacementMap(xChannelSelector: "R", yChannelSelector: "G", scale: "30", in: "SourceGraphic", in2: "warp")
              ])
            end
          end
        end
      end

      def filter_style
        element_tag(:style, "##{glass_id}{filter:url(##{filter_id})}".html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- built from the instance id alone
      end

      def glass_id = @glass_id ||= poetry_instance_id("cult-ui-distorted-glass")

      def filter_id = "#{glass_id}-noise"

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has no
      # request or session to keep one in.
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
