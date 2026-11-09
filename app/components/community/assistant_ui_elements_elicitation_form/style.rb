# frozen_string_literal: true

module Community
  module AssistantUiElementsElicitationForm
    # The original's classes over the shared surfaces; emerald-500 becomes
    # the theme's success token. A pill's chosen look and the toggle's on
    # look key on data-chosen / data-checked, so the controller flips one
    # attribute and the classes follow.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper
      PILL = "rounded-full px-2.5 py-1 text-xs transition-colors #{S::FIELD} text-muted-foreground " \
             "data-[chosen=true]:bg-foreground data-[chosen=true]:text-background"
      FOCUS = "outline-none focus-visible:ring-1 focus-visible:ring-foreground/20"

      base "#{S::PAPER} flex w-full max-w-sm flex-col gap-3.5 rounded-[20px] p-4"

      element :form, "contents"
      element :decline_form, "hidden"
      element :header, "flex items-center gap-2.5"
      element :tile, "flex size-7 shrink-0 items-center justify-center rounded-lg bg-foreground/[0.05] text-muted-foreground"
      element :icon, "size-3.5 shrink-0"
      element :server, "min-w-0 flex-1 truncate text-[13.5px] font-medium"
      element :status, "#{S::MONO} shrink-0 text-muted-foreground"
      element :message, "text-xs leading-relaxed text-muted-foreground"
      element :fields, "flex flex-col gap-2.5"
      element :field, "flex flex-col gap-1"
      element :label, "#{S::MONO} text-muted-foreground"
      element :required, "text-muted-foreground"
      element :choices, "flex flex-wrap gap-1.5"
      element :pill, PILL
      element :pill_button, "#{PILL} #{FOCUS}"
      element :toggle, "group flex items-center gap-2"
      element :toggle_button, "group flex w-fit items-center gap-2 rounded-lg #{FOCUS}"
      element :track, "flex h-4 w-7 items-center rounded-full bg-foreground/15 p-0.5 transition-colors duration-200 " \
                      "group-data-[checked=true]:bg-foreground/80"
      element :thumb, "size-3 rounded-full bg-background transition-transform duration-200 motion-reduce:transition-none " \
                      "group-data-[checked=true]:translate-x-3"
      element :toggle_on, "hidden text-xs text-muted-foreground group-data-[checked=true]:inline"
      element :toggle_off, "text-xs text-muted-foreground group-data-[checked=true]:hidden"
      element :input, "#{S::FIELD} rounded-lg px-2.5 py-1.5 text-xs text-foreground/80 #{FOCUS}"
      element :value, "#{S::FIELD} rounded-lg px-2.5 py-1.5 text-xs text-foreground/80"
      element :actions, "flex h-8 items-center justify-end gap-2"
      element :decline, "h-8 rounded-full px-3.5 text-xs font-medium text-muted-foreground transition-[background-color,color,scale] duration-150 " \
                        "hover:bg-foreground/[0.06] hover:text-foreground/90 active:scale-[0.96] disabled:pointer-events-none disabled:opacity-40"
      element :send, "#{S::INK_BUTTON} flex h-8 items-center rounded-full px-3.5 text-xs font-medium disabled:pointer-events-none disabled:opacity-40"
      element :receipt, "community-assistant-ui-elements-elicitation-form-receipt flex items-center gap-2 text-xs text-muted-foreground outline-hidden"
      element :receipt_check, "size-3.5 shrink-0 text-success"
      element :receipt_x, "size-3.5 shrink-0 text-muted-foreground"
    end
  end
end
