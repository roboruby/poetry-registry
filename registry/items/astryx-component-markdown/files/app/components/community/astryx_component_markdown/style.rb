# frozen_string_literal: true

module Community
  module AstryxComponentMarkdown
    # The classes the markdown's stylesheet reads. The root carries the
    # code block's and the divider's scope classes, so the code blocks and
    # rules inside it wear those looks; the body type, the space between
    # blocks, the prose width, the tables' grid and the marks are rules on
    # the root class and the data attributes inside it.
    class Style < Poetry::Core::Style
      base "astryx-component-markdown astryx-component-code-block astryx-component-divider"

      element :code, ""
      element :list, ""
      element :table, ""
      element :image_block, ""
      element :image, ""
      element :missing_image, ""
    end
  end
end
