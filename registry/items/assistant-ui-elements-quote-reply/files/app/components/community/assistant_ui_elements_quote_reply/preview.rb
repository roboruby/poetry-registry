# frozen_string_literal: true

module Community
  module AssistantUiElementsQuoteReply
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          before: "The migration runs in two phases. ",
          selection: "First, every row is copied to the new table while writes continue,",
          after: " then a short lock swaps the tables in place.",
          actions: [ { key: "quote", label: "Quote", icon: "quote" }, { key: "explain", label: "Explain", icon: "explain" }, { key: "rewrite", label: "Rewrite", icon: "rewrite" } ],
          toolbar_visible: true,
          action_url: "/threads/t1/quote"
        )
      end
    end
  end
end
