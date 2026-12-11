# frozen_string_literal: true

module Community
  module AstryxComponentComplexSelector
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "preview-fruit", name: "fruit", label: "Fruit", value: "apple", trigger_label: "Apple",
                         control_class: "w-70") do |selector|
          selector.helpers.safe_join(
            [ %w[apple Apple], %w[pear Pear], %w[plum Plum] ].map do |value, text|
              selector.helpers.tag.button(text, type: "button", **selector.choice_attributes(value:, label: text))
            end
          )
        end
      end

      def secondary
        render_component(id: "preview-team", label: "Team", variant: :secondary, placeholder: "Choose a team",
                         control_class: "w-60") do |selector|
          selector.helpers.tag.button("Design", type: "button", **selector.choice_attributes(value: "design", label: "Design"))
        end
      end

      def disabled
        render_component(id: "preview-region", label: "Region", value: "eu", trigger_label: "Europe", disabled: true,
                         disabled_message: "You need the Editor role to change this", control_class: "w-60") do |selector|
          selector.helpers.tag.button("Europe", type: "button", **selector.choice_attributes(value: "eu", label: "Europe"))
        end
      end
    end
  end
end
