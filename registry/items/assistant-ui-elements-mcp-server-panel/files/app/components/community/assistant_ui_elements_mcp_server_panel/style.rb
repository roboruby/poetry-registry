# frozen_string_literal: true

module Community
  module AssistantUiElementsMcpServerPanel
    # The original's classes over the shared surfaces; emerald, amber and red
    # become the theme's success, warning and destructive tokens.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper

      base "#{S::PAPER} flex w-full min-w-0 max-w-sm flex-col gap-1 rounded-2xl p-3"

      element :header, "flex items-baseline justify-between px-1 pb-1"
      element :heading, "text-[13.5px] font-medium"
      element :count, "#{S::MONO} text-muted-foreground tabular-nums"
      element :server, "group/server flex flex-col"
      element :row, "flex items-center gap-2.5 rounded-xl px-1.5 py-2 text-start"
      element :row_toggle, "w-full hover:bg-foreground/[0.04] transition-colors"
      element :chevron, "text-muted-foreground size-3 shrink-0 transition-transform duration-200 group-data-[expanded=true]/server:rotate-90 motion-reduce:transition-none"
      element :plug, "text-muted-foreground size-3.5 shrink-0"
      element :name, "min-w-0 flex-1 truncate text-[13.5px]"
      element :tools_count, "#{S::MONO} text-muted-foreground shrink-0"
      element :dot, "size-1.5 shrink-0 rounded-full"
      element :dot_connected, "bg-success"
      element :dot_connecting, "bg-foreground/30 animate-pulse motion-reduce:animate-none"
      element :dot_needs_auth, "bg-warning"
      element :dot_failed, "bg-destructive"
      element :panel, "flex flex-col gap-1.5 px-1.5 ps-8 pb-2 animate-[community-assistant-ui-elements-mcp-server-panel-in_200ms_both] motion-reduce:animate-none"
      element :line, "flex items-center gap-2"
      element :muted, "#{S::MONO} text-muted-foreground"
      element :form, "ms-auto"
      element :authorize, "rounded-full bg-warning/15 px-2 py-0.5 text-[11px] font-medium text-warning transition-[background-color,scale] duration-150 hover:bg-warning/25 active:scale-[0.96] motion-reduce:transition-none"
      element :tools, "flex flex-wrap gap-1"
      element :tool, "#{S::FIELD} #{S::MONO} text-muted-foreground rounded-md px-1.5 py-0.5"
    end
  end
end
