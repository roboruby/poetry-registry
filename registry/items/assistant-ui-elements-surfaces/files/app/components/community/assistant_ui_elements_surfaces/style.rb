# frozen_string_literal: true

module Community
  module AssistantUiElementsSurfaces
    # ShimmerLabel takes no dictionary classes (the shimmer is Poetry's
    # utility, added while active); SwapLabel's box and layers are
    # the original's, from the surfaces module.
    class Style < Poetry::Core::Style
      variant :kind, shimmer: "", swap: Community::AssistantUiElementsSurfacesHelper::SWAP_BOX

      element :layer, Community::AssistantUiElementsSurfacesHelper::LABEL_SWAP
    end
  end
end
