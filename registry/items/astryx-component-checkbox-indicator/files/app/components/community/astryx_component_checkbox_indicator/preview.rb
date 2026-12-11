# frozen_string_literal: true

module Community
  module AstryxComponentCheckboxIndicator
    class Preview < Poetry::Core::Preview::Base
      def checked = render_component(state: :checked)

      def disabled = render_component(state: :checked, disabled: true)

      def indeterminate = render_component(state: :indeterminate)

      def unchecked = render_component(state: :unchecked)
    end
  end
end
