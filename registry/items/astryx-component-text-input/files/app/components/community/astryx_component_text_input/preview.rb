# frozen_string_literal: true

module Community
  module AstryxComponentTextInput
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "preview-name", name: "name", label: "Name", placeholder: "Enter your name")
      end

      def search
        render_component(id: "preview-search", label: "Search projects", label_hidden: true, type: :search, start_icon: :search,
                         placeholder: "Search projects…", clear: true, value: "design systems")
      end

      def described
        render_component(id: "preview-email", name: "email", label: "Email", type: :email, required: true,
                         description: "We'll send a confirmation link to this address", placeholder: "you@example.com")
      end

      def error
        render_component(id: "preview-error", label: "Email", value: "sarah@", status: :error,
                         status_message: "Please enter a valid email address.")
      end

      def loading
        render_component(id: "preview-loading", label: "Username", value: "sarahc", loading: true)
      end

      def disabled
        render_component(id: "preview-locked", label: "Owner", value: "Sarah", disabled: true,
                         disabled_message: "You need the Editor role to change this")
      end

      def code
        render_component(id: "preview-code", name: "code", label: "Verification code", autocomplete: "one-time-code",
                         input_attributes: { inputmode: "numeric", enterkeyhint: "done", maxlength: 6 })
      end

      def alone
        render_component(id: "preview-seats", label: "Seats", labelled_by: "preview-seats-heading", size: :sm)
      end
    end
  end
end
