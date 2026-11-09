# frozen_string_literal: true

module Community
  module AssistantUiElementsCanvasSplit
    class Preview < Poetry::Core::Preview::Base
      def saved
        render_component(title: "Launch plan", version: 3, saved: true, close_url: "#") do |canvas|
          canvas.with_message(speaker: "user") { "Draft a launch plan for the beta." }
          canvas.with_message(speaker: "assistant") { "Here is a first pass in the canvas." }
          canvas.with_line(heading: true) { "Beta launch plan" }
          canvas.with_line { "Open the waitlist to the first 500 teams." }
        end
      end

      def writing
        render_component(title: "Launch plan", version: 4, saved: false, writing: true) do |canvas|
          canvas.with_message(speaker: "user") { "Add a pricing section." }
          canvas.with_line(heading: true) { "Pricing" }
        end
      end
    end
  end
end
