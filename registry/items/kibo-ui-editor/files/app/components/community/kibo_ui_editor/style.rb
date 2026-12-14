# frozen_string_literal: true

module Community
  module KiboUiEditor
    # The root's class scopes the item's stylesheet: the engine's base
    # rules, the placeholder, the code block's colours and the bubble
    # menu's rounded ends. The menus and the count carry the original's
    # utilities.
    class Style < Poetry::Core::Style
      base "kibo-ui-editor min-w-0"

      element :content, ""
      element :document, "tiptap ProseMirror"
      element :floating_menu, "kibo-ui-editor-floating flex items-center bg-secondary"
      element :bubble_menu, "kibo-ui-editor-bubble flex rounded-xl border bg-background p-0.5 shadow"
      element :slash_menu, "kibo-ui-editor-slash z-50 w-max max-w-[350px]"
      element :link_form, "flex p-1"
      element :count, "absolute right-4 bottom-4 rounded-md border bg-background p-2 text-muted-foreground text-sm shadow"
      element :count_value, ""
      element :value, ""
    end
  end
end
