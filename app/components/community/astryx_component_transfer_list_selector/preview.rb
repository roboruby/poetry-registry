# frozen_string_literal: true

module Community
  module AstryxComponentTransferListSelector
    class Preview < Poetry::Core::Preview::Base
      FIELDS = [
        { value: "name", label: "Name", transfer_disabled: true, disabled_message: "Name must remain visible." },
        { value: "status", label: "Status" },
        { value: "owner", label: "Owner" },
        { value: "priority", label: "Priority" },
        { value: "due", label: "Due date" }
      ].freeze

      def default
        render_component(id: "preview-fields", label: "Visible fields", name: "fields", options: FIELDS, value: %w[name status])
      end

      def staged
        render_component(id: "preview-staged", label: "Visible fields", options: FIELDS, value: %w[name status],
                         commit: :staged, select_all: true, clear: true)
      end

      def disabled
        render_component(id: "preview-disabled", label: "Visible fields", options: FIELDS, value: %w[name], disabled: true)
      end
    end
  end
end
