# frozen_string_literal: true

module Community
  module MotionPrimitivesDialog
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do
          render Poetry::Ui::Dialog::Component.new(content_class: "sm:max-w-md") do |dialog|
            dialog.with_trigger { "Join the waitlist" }
            dialog.with_title { "Join the waitlist" }
            dialog.with_description { "Enter your email address to receive updates when we launch." }
          end
        end
      end
    end
  end
end
