# frozen_string_literal: true

module Community
  module AstryxComponentSyntaxTheme
    # The wrapper lays out as its children (display: contents); the syntax
    # colours live in its scoped <style> block.
    class Style < Poetry::Core::Style
      base "contents"
    end
  end
end
