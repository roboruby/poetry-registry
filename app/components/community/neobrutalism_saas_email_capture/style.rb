# frozen_string_literal: true

module Community
  module NeobrutalismSaasEmailCapture
    # The look is the item's stylesheet (the Neobrutalism tokens resolve
    # there); the classes here are the layout of the form and of the line.
    class Style < Poetry::Core::Style
      base "neobrutalism-saas-email-capture neobrutalism-input neobrutalism-button"

      variant :layout,
              form: "flex w-full max-w-md flex-col gap-3 sm:flex-row",
              line: "neobrutalism-saas-email-capture-line neobrutalism-saas-email-capture-box neobrutalism-saas-email-capture-shadow " \
                    "neobrutalism-saas-email-capture-fill-chart-4 flex h-11 w-fit items-center gap-2 px-4 text-sm"

      element :input, "h-11"
      element :button, "shrink-0"
    end
  end
end
