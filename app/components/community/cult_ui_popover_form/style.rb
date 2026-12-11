# frozen_string_literal: true

module Community
  module CultUiPopoverForm
    # Style dictionary for the popover form. Layout, tokens and type are
    # classes here; the sizes, the corners, the layout transition, the
    # crossfade, the stage's scale and the swaps (form to success, words to
    # spinner) are in the item's stylesheet, which reads the root's
    # data-open and data-state. The state classes below key on the same
    # attributes through the root's named group.
    class Style < Poetry::Core::Style
      base "group/cult-ui-popover-form flex min-h-[300px] w-full items-center justify-center"

      element :anchor, "relative"
      # The original's trigger: a bordered 36 px button with 8 px corners,
      # hidden while the surface covers it.
      element :trigger, "flex h-9 cursor-pointer items-center rounded-[8px] border bg-card px-3 text-sm font-medium " \
                        "whitespace-nowrap outline-none focus-visible:border-ring focus-visible:ring-[3px] " \
                        "focus-visible:ring-ring/50 group-data-[open=true]/cult-ui-popover-form:invisible"
      element :surface, "absolute top-1/2 left-1/2 z-10 -translate-x-1/2 -translate-y-1/2 outline-none"
      element :face, "pointer-events-none absolute inset-0 rounded-[inherit] border bg-card"
      element :title, "absolute text-sm font-medium whitespace-nowrap"
      element :panel, "absolute inset-0 overflow-hidden rounded-[inherit] bg-muted shadow-(--cult-ui-popover-form-panel-shadow)"
      element :stage, "absolute top-0 left-0 origin-top-left p-1"

      # The close chevron in its notch, gone in success.
      element :notch, "absolute -top-[5px] left-1/2 z-20 flex h-[26px] w-[12px] -translate-x-1/2 items-center " \
                      "justify-center group-data-[state=success]/cult-ui-popover-form:hidden"
      element :notch_shape, "mt-px shrink-0 rotate-90"
      element :close, "absolute z-10 -mt-1 flex h-[6px] w-[10px] cursor-pointer items-center justify-center " \
                      "rounded-full text-muted-foreground outline-none hover:text-foreground focus-visible:ring-2 " \
                      "focus-visible:ring-ring"
      element :close_icon, "size-2.5 shrink-0 text-muted-foreground/80"

      element :views, "grid h-full"
      element :content, "col-start-1 row-start-1 h-full min-h-0 rounded-[10px] border bg-card"
      element :form, "flex h-full flex-col"
      element :success, "col-start-1 row-start-1 flex h-full flex-col items-center justify-center"
      element :check, "-mt-1 size-8 shrink-0 text-primary"
      element :success_title, "mt-2 mb-1 text-sm font-medium text-primary"
      element :success_description, "mx-auto max-w-xs text-center text-sm text-pretty text-muted-foreground"

      # The original's send button: primary from 90% down to full, with
      # its inset highlight, drop and hairline.
      element :submit, "ml-auto grid h-6 w-26 shrink-0 cursor-pointer items-center overflow-hidden rounded-md " \
                       "bg-linear-to-b from-primary/90 to-primary px-3 text-xs font-semibold text-primary-foreground " \
                       "shadow-(--cult-ui-popover-form-submit-shadow) outline-none focus-visible:ring-2 " \
                       "focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-card"
      element :submit_label, "col-start-1 row-start-1 flex w-full items-center justify-center"
      element :spinner, "col-start-1 row-start-1 flex w-full items-center justify-center"
      element :spinner_icon, "size-3 animate-spin"

      element :separator, "pointer-events-none absolute top-[-1px] right-0 left-0"
      element :separator_line, "stroke-border"
      element :cut_out_left, "pointer-events-none absolute top-0 left-0 -translate-x-[1.5px] -translate-y-1/2"
      element :cut_out_right, "pointer-events-none absolute top-0 right-0 translate-x-[1.5px] -translate-y-1/2 rotate-180"
      element :cut_out_fill, "fill-muted"
      element :cut_out_edge, "stroke-border"
    end
  end
end
