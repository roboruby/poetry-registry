# frozen_string_literal: true

module Community
  module MagicuiKineticText
    # Style dictionary: the root is a wrapping flex row in a light weight;
    # each letter transitions weight, outline and padding, driven by hover
    # on itself and on the letters either side.
    class Style < Poetry::Core::Style
      base "flex flex-wrap font-[300]"

      element :letter, "[will-change:font-weight,-webkit-text-stroke-width,padding] [-webkit-text-stroke-color:transparent] [-webkit-text-stroke-width:var(--text-stroke-width)] [transition:font-weight_0.4s,_-webkit-text-stroke-color_0.4s,_padding_0.4s] hover:[padding-inline:var(--hover-padding)] hover:font-[900] hover:[-webkit-text-stroke-color:currentcolor] hover:[-webkit-text-stroke-width:calc(var(--text-stroke-width)*2)] has-[+span+span:hover]:font-[400] has-[+span:hover]:[padding-inline:var(--hover-padding)] has-[+span:hover]:font-[600] [:hover+&]:[padding-inline:var(--hover-padding)] [:hover+&]:font-[600] [:hover+span+&]:font-[400] motion-reduce:transition-none"
    end
  end
end
