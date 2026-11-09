# frozen_string_literal: true

module Community
  module AssistantUiMcpConfig
    # Style dictionary for the MCP servers dialog: the trigger, a panel up
    # to 32rem, bordered server cards (a destructive border on error), a
    # muted icon tile, the destructive error strip and the add form.
    class Style < Poetry::Core::Style
      base "contents"

      element :trigger, "gap-2"
      element :content, "sm:max-w-lg"
      element :sections, "flex flex-col gap-4"
      element :section, "flex flex-col gap-2"
      element :section_title, "text-xs font-medium tracking-wide text-muted-foreground uppercase"
      element :list, "flex flex-col gap-2"
      element :card, "flex flex-col gap-2 rounded-lg border p-3 data-[connection-state=error]:border-destructive/40"
      element :card_row, "flex items-center gap-3"
      element :avatar, "flex size-8 shrink-0 items-center justify-center overflow-hidden rounded-md border bg-muted text-muted-foreground"
      element :avatar_image, "size-full object-cover"
      element :identity, "flex min-w-0 flex-1 flex-col"
      element :name, "truncate text-sm font-medium"
      element :status_line, "flex items-center gap-1.5 text-xs text-muted-foreground"
      element :spinner, "size-3 animate-spin motion-reduce:animate-none"
      element :card_actions, "flex items-center gap-1"
      element :actions, "flex flex-wrap gap-2"
      element :action, "gap-2"
      element :remove, "size-7! text-muted-foreground hover:text-destructive"
      element :error, "flex items-start gap-2 rounded-md border border-destructive/40 bg-destructive/5 px-2 py-1.5 text-xs text-destructive"
      element :error_icon, "mt-0.5 size-3.5 shrink-0"
      element :error_text, "break-words"
      element :add_trigger, "justify-start gap-2 rounded-lg px-3"
      element :add_form, "flex flex-col gap-3 rounded-lg border p-3"
      element :add_header, "flex items-center justify-between"
      element :add_title, "text-sm font-medium"
      element :close, "size-7! text-muted-foreground"
      element :add_error, "text-xs text-destructive"
      element :add_buttons, "flex justify-end gap-2"
    end
  end
end
