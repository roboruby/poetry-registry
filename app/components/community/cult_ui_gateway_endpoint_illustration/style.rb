# frozen_string_literal: true

module Community
  module CultUiGatewayEndpointIllustration
    # Style dictionary for the illustration: a block-level SVG that never
    # outgrows its container.
    class Style < Poetry::Core::Style
      base "block max-w-full"
    end
  end
end
