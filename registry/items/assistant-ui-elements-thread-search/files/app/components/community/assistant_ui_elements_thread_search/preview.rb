# frozen_string_literal: true

module Community
  module AssistantUiElementsThreadSearch
    class Preview < Poetry::Core::Preview::Base
      THREADS = [
        { id: "t1", title: "Rails 8.1 upgrade plan", group: "Today", preview: "Start with the deprecations in config/", pinned: true },
        { id: "t2", title: "Retry failed Solid Queue jobs", group: "Today", preview: "retry_on with polynomially_longer backoff" },
        { id: "t3", title: "Kamal deploy hangs on healthcheck", group: "Yesterday", preview: "The /up route answered 301 behind the proxy" },
        { id: "t4", title: "Stimulus state after a morph", group: "Previous 7 days", preview: "Re-apply what the controller writes" }
      ].freeze

      def default = render_component(threads: THREADS, active_id: "t1", select_url: "/threads/select")
      def filtered = render_component(threads: THREADS, query: "retry", active_id: "t2", select_url: "/threads/select")
      def empty = render_component(threads: THREADS, query: "graphql", active_id: "t1")
    end
  end
end
