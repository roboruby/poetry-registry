# frozen_string_literal: true

module Community
  module AstryxComponentFieldStatus
    class Preview < Poetry::Core::Preview::Base
      def detached_error = render_component(type: :error, message: "This field is required", variant: :detached)

      def detached_warning = render_component(type: :warning, message: "This username is already taken by another team", variant: :detached)

      def detached_success = render_component(type: :success, message: "Your changes have been saved", variant: :detached)

      def attached = render_component(type: :error, message: "Enter a valid email address")
    end
  end
end
