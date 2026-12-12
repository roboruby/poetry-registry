# frozen_string_literal: true

module Community
  module AstryxComponentToggleButtonGroup
    # The classes the group's stylesheet reads: its own row, and the toggle
    # button restyle's scope class so every member wears that look.
    class Style < Poetry::Core::Style
      base "astryx-component-toggle-button-group astryx-component-toggle-button"
    end
  end
end
