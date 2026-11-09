# frozen_string_literal: true

module Community
  module AssistantUiElementsDraftRestore
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(draft: "Can you rewrite the intro so it leads with the pricing change?", saved_at: "2 min ago",
                         restore_url: "/drafts/1/restore", discard_url: "/drafts/1")
      end

      def without_urls
        render_component(draft: "Compare the two vendors on support SLAs", saved_at: "yesterday")
      end
    end
  end
end
