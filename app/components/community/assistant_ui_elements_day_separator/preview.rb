# frozen_string_literal: true

module Community
  module AssistantUiElementsDaySeparator
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(messages: [
          { id: "d1", day: "Mon, Nov 3", time: "09:12", role: "user", text: "Can you summarise the Q3 churn numbers?" },
          { id: "d2", day: "Mon, Nov 3", time: "09:12", role: "assistant", text: "Churn fell to 2.1% in Q3, down from 2.8%." },
          { id: "d3", day: "Today", time: "08:05", role: "user", text: "Draft the board slide from both." }
        ])
      end
    end
  end
end
