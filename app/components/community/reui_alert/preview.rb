# frozen_string_literal: true

module Community
  module ReuiAlert
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |alert|
          safe_join([ alert.title { "Alert!" }, alert.description { "This is an alert with a title and description." } ])
        end
      end

      def success
        render_component(variant: :success) do |alert|
          safe_join([ poetry_icon(name: :"circle-check"), alert.title { "Success! All good" },
                      alert.description { "Everything is working as expected." } ])
        end
      end

      def with_actions
        render_component do |alert|
          safe_join([ poetry_icon(name: :"shield-check"),
                      alert.description { "Update your password and enable 2FA." },
                      alert.action do
                        safe_join([ poetry_button(variant: :outline, size: :xs) { "Dismiss" },
                                    poetry_button(size: :xs) { "Update" } ])
                      end ])
        end
      end
    end
  end
end
