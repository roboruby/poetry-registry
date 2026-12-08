# frozen_string_literal: true

module Community
  module AssistantUiElementsComposer
    # Style dictionary: the original's classes part by part, with the
    # surfaces vocabulary by full name. A menu's open look and a row's
    # active look key on data-open and data-active, which the server sets
    # and the controller moves.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper

      base "relative w-full max-w-lg"

      element :form, "contents"
      element :bar, "#{S::PAPER} flex w-full flex-col gap-2 rounded-[24px] p-2.5 transition-colors " \
                    "data-[drag-active]:bg-chart-2/[0.04] dark:data-[drag-active]:bg-chart-2/10"
      element :default_submit, "sr-only"

      element :menu, "#{S::FLOATING} absolute bottom-full z-10 mb-2 flex w-72 flex-col gap-0.5 rounded-2xl p-1.5 " \
                     "transition-[opacity,scale] duration-200 ease-[cubic-bezier(0.23,1,0.32,1)] motion-reduce:transition-none " \
                     "pointer-events-none scale-[0.97] opacity-0 " \
                     "data-[open]:pointer-events-auto data-[open]:scale-100 data-[open]:opacity-100"
      element :menu_start, "start-0 origin-bottom-left"
      element :menu_end, "end-0 origin-bottom-right"
      element :menu_item, "flex w-full items-center gap-2.5 rounded-[10px] px-2.5 py-2 text-[13.5px] transition-colors " \
                          "outline-hidden hover:bg-foreground/[0.04] focus-visible:bg-foreground/[0.04] " \
                          "data-[active]:bg-foreground/[0.04] dark:data-[active]:bg-foreground/[0.06] " \
                          "forced-colors:data-[active]:border"
      element :command_icon, "text-muted-foreground size-3.5 shrink-0"
      element :command_name, "font-medium"
      element :command_description, "text-muted-foreground flex-1 truncate text-start text-xs"
      element :kbd, "bg-foreground/[0.06] text-muted-foreground rounded px-1 font-mono text-[10px]"
      element :avatar, "bg-foreground/[0.06] text-muted-foreground flex size-5 shrink-0 items-center justify-center " \
                       "rounded-full text-[9px] font-medium"
      element :person_name, "flex-1 truncate text-start"
      element :mono, "#{S::MONO} text-muted-foreground tabular-nums"
      element :model_name, "flex-1 text-start"
      element :check_slot, "flex w-4 justify-end"
      element :check, "community-assistant-ui-elements-composer-check size-3.5"

      element :attachments, "flex flex-wrap gap-2"
      element :attachment, "#{S::FIELD} relative flex items-center gap-2.5 overflow-hidden rounded-[14px] py-1.5 ps-1.5 pe-2.5"
      element :attachment_icon, "bg-background text-muted-foreground flex size-8 shrink-0 items-center justify-center " \
                                "rounded-[10px] dark:bg-foreground/10 [&_svg]:size-4"
      element :attachment_text, "flex flex-col"
      element :attachment_name, "max-w-36 truncate text-xs font-medium"
      element :attachment_meta, "text-muted-foreground text-[11px]"
      element :attachment_meta_error, "text-destructive/80 text-[11px]"
      element :attachment_end, "ms-1 flex w-5 items-center justify-end"
      element :spinner, "text-muted-foreground size-3.5 animate-spin motion-reduce:animate-none"
      element :remove, "#{S::GHOST_BUTTON} size-5 [&_svg]:size-3"
      element :done, "text-success size-3.5"
      element :progress, "bg-chart-2/70 absolute inset-x-0 bottom-0 h-0.5 transition-[width] duration-300"

      element :input, "placeholder:text-muted-foreground caret-chart-2 min-h-11 w-full bg-transparent px-3 text-[15px] outline-none"

      element :voice, "flex min-h-11 items-center gap-3 ps-3"
      element :voice_dot, "bg-chart-2 size-1.5 animate-pulse rounded-full motion-reduce:animate-none"
      element :voice_bars, "flex h-6 items-center gap-[3px]"
      element :voice_bar, "w-0.5 rounded-full transition-[height,background-color] duration-150 motion-reduce:transition-none"
      element :voice_bar_live, "bg-foreground/50"
      element :voice_bar_flat, "bg-foreground/25"
      element :voice_label, "text-muted-foreground relative text-[13px]"

      element :toolbar, "flex items-center justify-between"
      element :actions, "flex items-center gap-1.5"
      element :attach, "#{S::GHOST_BUTTON} size-8 disabled:pointer-events-none disabled:opacity-30 [&_svg]:size-4"
      element :model, "relative"
      element :model_trigger, "text-muted-foreground hover:bg-foreground/[0.06] hover:text-foreground/90 " \
                              "dark:hover:bg-foreground/[0.09] flex h-8 items-center gap-1.5 rounded-full px-3 " \
                              "text-[12.5px] transition-colors outline-hidden focus-visible:ring-1 focus-visible:ring-foreground/20"
      element :chevron, "size-3 opacity-60"

      element :context, "group/ctx relative"
      element :context_panel, "#{S::FLOATING} absolute end-0 bottom-full z-10 mb-2 flex w-60 origin-bottom-right flex-col " \
                              "gap-3.5 rounded-2xl p-4 transition-[opacity,scale] duration-200 " \
                              "ease-[cubic-bezier(0.23,1,0.32,1)] motion-reduce:transition-none " \
                              "pointer-events-none scale-[0.97] opacity-0 " \
                              "group-hover/ctx:pointer-events-auto group-hover/ctx:scale-100 group-hover/ctx:opacity-100 " \
                              "group-focus-within/ctx:pointer-events-auto group-focus-within/ctx:scale-100 " \
                              "group-focus-within/ctx:opacity-100"
      element :context_head, "flex items-baseline justify-between"
      element :context_title, "text-[13.5px] font-medium"
      element :context_percent, "#{S::MONO} text-muted-foreground tabular-nums"
      element :context_percent_warn, "#{S::MONO} text-destructive tabular-nums"
      element :context_track, "bg-foreground/[0.06] inset-ring-border flex h-[5px] w-full gap-px overflow-hidden rounded-full " \
                              "inset-ring forced-colors:border"
      element :context_segment, "h-full transition-[width] duration-700 forced-color-adjust-none motion-reduce:transition-none"
      element :context_rows, "flex flex-col gap-2"
      element :context_row, "text-muted-foreground flex items-center gap-2.5 text-[13px]"
      element :context_dot, "size-1.5 rounded-full forced-color-adjust-none"
      element :context_label, "flex-1"
      element :context_rule, "bg-foreground/[0.06] h-px"
      element :context_total, "text-muted-foreground flex items-center justify-between text-[13px]"
      element :context_button, "#{S::GHOST_BUTTON} size-8"
      element :context_button_warn, "#{S::GHOST_BUTTON} text-destructive size-8"
      element :ring, "size-4 -rotate-90"
      element :ring_track, "stroke-border"
      element :ring_fill, "stroke-current transition-[stroke-dashoffset] duration-700 motion-reduce:transition-none"
      element :segment_system, "bg-foreground/25"
      element :segment_tools, "bg-foreground/45"
      element :segment_messages, "bg-foreground/80"

      element :voice_button_ink, "#{S::INK_BUTTON} flex size-8 items-center justify-center rounded-full"
      element :voice_button_ghost, "#{S::GHOST_BUTTON} size-8"
      element :voice_stop_icon, "size-3 fill-current"
      element :mic_icon, "size-4"

      element :send, "grid size-8 place-items-center rounded-full disabled:opacity-50"
      element :send_ink, S::INK_BUTTON
      element :send_idle, "bg-foreground/[0.06] text-muted-foreground inset-ring-border dark:bg-foreground/[0.09] inset-ring " \
                          "transition-colors forced-colors:border forced-colors:border-[GrayText] forced-colors:text-[GrayText]"
      element :send_arrow, "#{S::ICON_SWAP} size-4"
      element :send_square, "#{S::ICON_SWAP} size-3 fill-current"
      element :swap_in, S::ICON_SWAP_IN
      element :swap_out, S::ICON_SWAP_OUT
    end
  end
end
