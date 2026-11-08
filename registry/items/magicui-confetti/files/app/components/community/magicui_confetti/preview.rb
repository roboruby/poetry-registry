# frozen_string_literal: true

module Community
  module MagicuiConfetti
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(trigger: :click) do
          render(Poetry::Ui::Button::Component.new) { "Confetti 🎉" }
        end
      end
    end
  end
end
