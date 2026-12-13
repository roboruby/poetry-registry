# frozen_string_literal: true

module Community
  module KiboUiCombobox
    # The combobox's classes. The trigger is an outline button as wide as
    # its words: 16px in, medium weight, the placeholder in the text colour
    # and the chevrons muted at full strength. The entries carry no check,
    # and the create row sits 24px clear of the list's edges, as the
    # original's empty state holds its button.
    class Style < Poetry::Core::Style
      base "max-w-full [&_[data-slot=combobox-trigger]]:px-4 [&_[data-slot=combobox-trigger]]:font-medium " \
           "[&_[data-slot=combobox-trigger][data-placeholder]]:text-foreground " \
           "[&_[data-slot=combobox-trigger]>svg]:text-muted-foreground [&_[data-slot=combobox-trigger]>svg]:opacity-100"

      element :trigger, "w-auto max-w-full"
      element :item, "[&>[data-slot=combobox-item-indicator]]:hidden data-[kibo-ui-combobox-create]:my-5"
    end
  end
end
