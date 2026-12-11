# frozen_string_literal: true

module Community
  module AstryxComponentRichtextRichTextView
    # The root wears the editor's document class, which scopes the type,
    # spacing and measure of every block, plus the box the original's view
    # sets: the full width of its container, positioned for the code block
    # headers and check boxes drawn over the content.
    class Style < Poetry::Core::Style
      base "astryx-component-richtext-rich-text-view " \
           "#{Community::AstryxComponentRichtextRichTextEditor::Document::SCOPE} relative block w-full min-w-0"
    end
  end
end
