# frozen_string_literal: true

module Community
  module AstryxComponentCollapsibleGroup
    # The root wears the collapsible restyle's scope, so every collapsible
    # inside it takes the Astryx look; the group's own rules are in the
    # item's stylesheet.
    class Style < Poetry::Core::Style
      base "astryx-component-collapsible-group astryx-component-collapsible"
    end
  end
end
