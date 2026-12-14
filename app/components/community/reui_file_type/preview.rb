# frozen_string_literal: true

module Community
  module ReuiFileType
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(type: "pdf")
      end

      def solid
        render_component(type: "xlsx", variant: :solid, size: :lg)
      end

      def family
        render_component(type: "folder")
      end

      def custom_label
        render_component(type: "docx", label: "V3")
      end
    end
  end
end
