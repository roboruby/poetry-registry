# frozen_string_literal: true

module Community
  module CultUiOnboarding
    # The onboarding's classes: a bordered card on the background with a
    # centred header (the title 30 px from 768 px), the steps in at least
    # 280 px between 32 px margins, and two equal buttons along the foot,
    # 42 px tall with 12 px corners, the forward one in the foreground's
    # colour. The parts carry the look the original's demo gives them: the
    # feature tabs and the choices are 12 px cards, tinted with the primary
    # colour while chosen; the pictures sit in rounded bordered frames
    # beside them, under them on a phone.
    class Style < Poetry::Core::Style
      base "flex flex-col rounded-xl border bg-background p-6 shadow-sm"

      element :header, "flex flex-col gap-2 text-center"
      element :heading, "flex flex-col gap-2"
      element :title, "text-lg leading-none font-semibold tracking-tighter text-foreground md:text-3xl"
      element :description, "text-sm text-muted-foreground md:text-base"
      element :indicator_frame, "pt-3"
      element :indicator, "flex items-center justify-center gap-2"
      element :dot, "rounded-full transition-all duration-200 data-[state=active]:bg-foreground " \
                    "data-[state=completed]:bg-foreground/60 data-[state=inactive]:bg-muted-foreground/30"
      element :dot_dots, "size-2 data-[state=active]:size-2.5"
      element :dot_pills, "h-1 max-w-8 flex-1"
      element :steps, "my-8 min-h-[280px]"
      element :step, ""
      element :navigation, "flex min-w-0 gap-3"
      element :back, "flex-1 rounded-xl py-5"
      element :next, "flex-1 rounded-xl bg-foreground py-5 text-background hover:bg-foreground/90"

      element :feature, "flex flex-col gap-4 md:flex-row md:gap-6"
      element :tabs, "order-2 flex w-full flex-col gap-3 md:order-1 md:w-1/2"
      element :tab, "group/cult-ui-onboarding-tab flex items-start gap-3 rounded-xl border p-4 text-left outline-none " \
                    "transition-all duration-200 focus-visible:ring-[3px] focus-visible:ring-ring/50 " \
                    "data-[state=active]:border-primary/30 data-[state=active]:bg-primary/10 " \
                    "data-[state=inactive]:border-transparent data-[state=inactive]:hover:bg-muted"
      element :tab_icon, "mt-0.5 size-5 shrink-0 text-muted-foreground " \
                         "group-data-[state=active]/cult-ui-onboarding-tab:text-primary"
      element :tab_text, "block"
      element :tab_title, "block text-sm font-medium text-foreground"
      element :tab_description, "mt-1 hidden text-sm leading-relaxed text-muted-foreground " \
                                "group-data-[state=active]/cult-ui-onboarding-tab:block"
      element :stage, "order-1 w-full md:order-2 md:w-1/2"
      element :frame, "relative aspect-[4/3] overflow-hidden rounded-xl border bg-muted"
      element :image, "absolute inset-0 size-full object-cover"

      element :question, "flex flex-col gap-4"
      element :question_head, "flex items-center gap-2"
      element :question_number, "inline-flex size-6 items-center justify-center rounded-lg bg-muted text-sm " \
                                "text-muted-foreground"
      element :question_title, "text-base font-medium text-foreground"
      element :question_foot, "flex items-center justify-between"
      element :question_note, "text-sm text-muted-foreground"
      element :question_back, "text-sm text-muted-foreground transition-colors hover:text-foreground"
      element :question_back_icon, "size-4"
      element :group, "grid grid-cols-2 gap-2 sm:gap-3"
      element :group_wide, "md:grid-cols-3"
      element :choice, "flex cursor-pointer items-center gap-2.5 rounded-xl border border-border bg-background px-4 py-3 " \
                       "text-left text-sm text-foreground transition-all duration-200 not-has-checked:hover:bg-muted " \
                       "has-checked:border-primary/30 has-checked:bg-primary/10 " \
                       "has-focus-visible:ring-[3px] has-focus-visible:ring-ring/50"
      element :choice_input, "sr-only"
      element :choice_icon, "size-4 shrink-0 text-muted-foreground"
      element :choice_label, ""

      element :tips, "flex flex-col gap-4 md:flex-row md:items-stretch md:gap-6"
      element :tips_body, "order-2 w-full md:order-1 md:w-1/2"
      element :tips_list, "flex h-full flex-col"
      element :tips_title, "mb-4 text-xs font-semibold tracking-wider text-muted-foreground uppercase"
      element :tips_items, "flex h-full flex-col justify-between gap-4"
      element :tip, "flex items-start gap-3"
      element :tip_number, "inline-flex size-6 shrink-0 items-center justify-center rounded-lg bg-muted text-sm " \
                           "text-muted-foreground"
      element :tip_text, "text-sm leading-relaxed text-foreground"
      element :tips_stage, "order-1 w-full md:order-2 md:w-1/2"
      element :tips_frame, "relative aspect-video w-full overflow-hidden rounded-xl border bg-background md:aspect-[4/3]"
      element :tips_image, "absolute inset-0 size-full object-cover"
    end
  end
end
