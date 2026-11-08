# frozen_string_literal: true

module Community
  module MotionPrimitivesDialog
    # The scope is a plain block wrapper: the dialogs inside it are styled
    # by the item's CSS through their own data-slot names.
    class Style < Poetry::Core::Style
      base "min-w-0"
    end
  end
end
