# frozen_string_literal: true

module Community
  module CultUiTextureButton
    # Style dictionary for the button, laid over Poetry's. The root is the
    # rim: a border and a one pixel padding over a background drawn from
    # its border edge, so the rim's gradient or wash shows through the
    # border. The face fills it with a top-to-bottom gradient whose stops
    # change on the button's hover and press. Every colour reads the
    # variant's custom properties from the item's stylesheet; these
    # utilities outrank the ghost variant's hover background underneath.
    # The type is regular weight, as in the original.
    class Style < Poetry::Core::Style
      base "h-auto items-stretch whitespace-normal border p-px font-normal bg-origin-border " \
           "border-(--cult-ui-texture-button-border) text-(--cult-ui-texture-button-fg) " \
           "bg-(--cult-ui-texture-button-rim-bg) bg-(image:--cult-ui-texture-button-rim) " \
           "hover:bg-(image:--cult-ui-texture-button-rim-hover) active:bg-(--cult-ui-texture-button-rim-bg-active)"

      # Every variant but icon spans its container and takes a two pixel
      # border in the dark scheme; minimal and icon change their rim at
      # once, the others ease it over 300 ms.
      variant :variant, {
        primary: "w-full transition duration-300 ease-in-out dark:border-2",
        accent: "w-full transition duration-300 ease-in-out dark:border-2",
        destructive: "w-full transition duration-300 ease-in-out dark:border-2",
        secondary: "w-full transition duration-300 ease-in-out dark:border-2",
        minimal: "w-full transition-none dark:border-2",
        icon: "w-auto transition-none"
      }

      variant :size, {
        default: "rounded-[12px]",
        sm: "rounded-[6px]",
        lg: "rounded-[12px]",
        icon: "rounded-full"
      }

      # The face: the content in a centred row, on a gradient whose stops
      # ease to the hover and pressed stops over 300 ms.
      element :face, "flex w-full items-center justify-center bg-gradient-to-b " \
                     "from-(--cult-ui-texture-button-face-from) to-(--cult-ui-texture-button-face-to) " \
                     "group-hover/button:from-(--cult-ui-texture-button-face-from-hover) " \
                     "group-hover/button:to-(--cult-ui-texture-button-face-to-hover) " \
                     "group-active/button:from-(--cult-ui-texture-button-face-from-active) " \
                     "group-active/button:to-(--cult-ui-texture-button-face-to-active) " \
                     "group-active/button:bg-(--cult-ui-texture-button-face-bg-active) " \
                     "transition duration-300 ease-in-out"

      # The face at each size: its padding, corner and type.
      element :face_default, "rounded-[10px] px-4 py-2 text-sm"
      element :face_sm, "rounded-[4px] px-4 py-1 text-xs"
      element :face_lg, "rounded-[10px] px-4 py-2 text-base"
      element :face_icon, "rounded-full p-1"

      # The coloured variants space a glyph from its text (face_gap); the
      # icon variant's face changes at once (face_still).
      element :face_gap, "gap-2"
      element :face_still, "transition-none"
    end
  end
end
