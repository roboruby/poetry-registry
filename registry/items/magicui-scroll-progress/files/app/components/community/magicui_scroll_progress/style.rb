# frozen_string_literal: true

module Community
  module MagicuiScrollProgress
    # The bar: a hairline whose gradient reads three colour variables.
    class Style < Poetry::Core::Style
      base "h-px bg-linear-to-r from-(--msp-from) via-(--msp-via) to-(--msp-to)"
      element :bar, "h-px bg-linear-to-r from-(--msp-from) via-(--msp-via) to-(--msp-to)"
    end
  end
end
