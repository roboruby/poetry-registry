# frozen_string_literal: true

module Community
  module AstryxComponentSyntaxTheme
    class Preview < Poetry::Core::Preview::Base
      CODE = "async function save() {\n  await api.update(values);\n  toast.show('Saved');\n}"

      def default = render_component(theme: :one_dark_pro) { |theme| block(theme.helpers) }
      def light = render_component(theme: :github_light) { |theme| block(theme.helpers) }

      private

      def block(view)
        view.poetry_code_block(code: CODE, language: "typescript", class: "astryx-component-code-block")
      end
    end
  end
end
