# frozen_string_literal: true

module Community
  module KiboUiCombobox
    class Preview < Poetry::Core::Preview::Base
      FRAMEWORKS = [
        { label: "Next.js", value: "next.js" }, { label: "SvelteKit", value: "sveltekit" },
        { label: "Nuxt.js", value: "nuxt.js" }, { label: "Remix", value: "remix" },
        { label: "Astro", value: "astro" }, { label: "Vite", value: "vite" }
      ].freeze

      def default
        render_component(data: FRAMEWORKS, type: "framework")
      end

      def chosen
        render_component(data: FRAMEWORKS, type: "framework", value: "astro", name: "framework")
      end

      def create_new
        render_component(data: FRAMEWORKS, type: "framework", create_new: true, trigger_class: "w-[300px]")
      end
    end
  end
end
