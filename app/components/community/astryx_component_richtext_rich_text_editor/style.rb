# frozen_string_literal: true

module Community
  module AstryxComponentRichtextRichTextEditor
    # The root's classes scope the item's stylesheet, which holds the look
    # in the base layer: the surface and its edge, focus, hover, status and
    # disabled looks, the writing area, the placeholder, the counter, the
    # toolbar's compact row and the document's type. The root also wears
    # the button and divider restyles, so the toolbar's controls take the
    # original's look.
    class Style < Poetry::Core::Style
      base "astryx-component-richtext-rich-text-editor astryx-component-button astryx-component-divider"

      element :box, "astryx-component-richtext-rich-text-editor-box"
      element :body, ""
      element :content, "astryx-component-richtext-rich-text-editor-document"
      element :placeholder, ""
      element :status, ""
      element :counter, ""
      element :count, ""
      element :counter_live, "sr-only"
      element :value, ""
      element :hint, "sr-only"
      element :actions, ""
      element :block, ""
      element :link_form, ""
      element :link_field, ""
      element :link_error, ""
    end
  end
end
