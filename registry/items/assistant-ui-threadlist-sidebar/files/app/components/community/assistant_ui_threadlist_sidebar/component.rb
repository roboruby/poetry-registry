# frozen_string_literal: true

module Community
  module AssistantUiThreadlistSidebar
    # The app shell for a chat: a sidebar column with a brand link at the
    # top, the person's threads (the merged assistant-ui-thread-list) in the
    # middle, a View Source link at the foot and an edge rail that collapses
    # the column, with the host's page beside it. The block is the page (the
    # sidebar's inset); put poetry_sidebar_trigger in it. collapsible:,
    # side:, variant: and open: go to Poetry's sidebar as the original's
    # props go to shadcn's; the thread options go to the thread list.
    #
    # Adapted from assistant-ui's threadlist-sidebar (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A chat layout
    #   <%= assistant_ui_threadlist_sidebar(threads: @threads.map(&:to_thread_hash), current_id: @thread&.id,
    #         new_url: new_thread_path, thread_url: "/threads/:id", rename_url: "/threads/:id",
    #         archive_url: "/threads/:id/archive", delete_url: "/threads/:id",
    #         open: cookies[:sidebar_state] != "false") do %>
    #     <header class="flex h-14 items-center gap-2 border-b px-4"><%= poetry_sidebar_trigger %></header>
    #     <%= render "threads/thread", thread: @thread %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_threadlist_sidebar

      # The original's GitHubIcon path (fill currentColor, 24x24).
      GITHUB_PATH = "M12 0c-6.626 0-12 5.373-12 12 0 5.302 3.438 9.8 8.207 11.387.599.111.793-.261.793-.577v-2.234c-3.338.726-4.033-1.416-4.033-1.416-.546-1.387-1.333-1.756-1.333-1.756-1.089-.745.083-.729.083-.729 1.205.084 1.839 1.237 1.839 1.237 1.07 1.834 2.807 1.304 3.492.997.107-.775.418-1.305.762-1.604-2.665-.305-5.467-1.334-5.467-5.931 0-1.311.469-2.381 1.236-3.221-.124-.303-.535-1.524.117-3.176 0 0 1.008-.322 3.301 1.23.957-.266 1.983-.399 3.003-.404 1.02.005 2.047.138 3.006.404 2.291-1.552 3.297-1.23 3.297-1.23.653 1.653.242 2.874.118 3.176.77.84 1.235 1.911 1.235 3.221 0 4.609-2.807 5.624-5.479 5.921.43.372.823 1.102.823 2.222v3.293c0 .319.192.694.801.576 4.765-1.589 8.199-6.086 8.199-11.386 0-6.627-5.373-12-12-12z"

      AGENT_RULES = [
        "The block is the page beside the column (the sidebar's inset): put poetry_sidebar_trigger in it.",
        "threads:, current_id: and the *_url: templates are the assistant-ui-thread-list options, passed through.",
        "home_url: and source_url: are the header and footer links; nil drops that link."
      ].freeze

      option :collapsible, :symbol, default: :offcanvas, doc: "Poetry's sidebar collapse mode: offcanvas, icon or none (none drops the rail)."
      option :side, :symbol, default: :left, doc: "Which edge the column hangs on: left or right."
      option :variant, :symbol, default: :sidebar, doc: "The column treatment: sidebar, floating or inset."
      option :open, :boolean, default: true, doc: "Expanded at first paint; feed it from the sidebar_state cookie."
      option :title, :string, default: "assistant-ui", doc: "The header link's name."
      option :home_url, :string, default: "https://assistant-ui.com", doc: "The header link (opens in a new tab); nil drops it."
      option :source_url, :string, default: "https://github.com/assistant-ui/assistant-ui", doc: "The footer View Source link (opens in a new tab); nil drops it."
      option :threads, ActiveModel::Type::Value.new, default: [], doc: "The thread list's threads, {id:, title:, status:, updated_at:} hashes."
      option :current_id, ActiveModel::Type::Value.new, doc: "The id of the thread on screen."
      option :loading, :boolean, default: false, doc: "Shows the thread list's skeleton."
      option :today, ActiveModel::Type::Value.new, doc: "The day the thread list's date groups count from."
      option :new_url, :string, doc: "Where New Thread goes."
      option :thread_url, :string, required: true, doc: "A thread's page, a template with :id."
      option :rename_url, :string, doc: "Where Rename sends PATCH, a template with :id."
      option :archive_url, :string, doc: "Where Archive posts, a template with :id."
      option :delete_url, :string, doc: "Where Delete sends DELETE, a template with :id."

      part "assistant-ui-threadlist-sidebar", "The shell root around Poetry's sidebar wrapper"
      part "assistant-ui-threadlist-sidebar-header-link", "The header's brand link (a large sidebar menu button)"
      part "assistant-ui-threadlist-sidebar-content", "The scrolling middle holding the thread list"
      part "assistant-ui-threadlist-sidebar-footer-link", "The footer's View Source link (a large sidebar menu button)"

      private

      def sidebar = Poetry::Ui::Sidebar::Style

      def home_href = Community::AssistantUiElementsHrefHelper.safe_href(home_url)

      def source_href = Community::AssistantUiElementsHrefHelper.safe_href(source_url)

      def shell_options = { collapsible:, side:, variant:, open: }

      def thread_list_options
        { threads:, current_id:, loading:, today:, new_url:, thread_url:, rename_url:, archive_url:, delete_url: }
      end

      def rail? = collapsible.to_s != "none"

      def header_classes = "#{sidebar.css(:header)} mb-2 border-b"

      def footer_classes = "#{sidebar.css(:footer)} border-t"

      def content_classes = "#{sidebar.css(:content)} px-2"

      # A large sidebar menu button as a link, as poetry_sidebar_menu_button(size: :lg, href:) draws it.
      def link_attributes(href, slot)
        { href:, target: "_blank", rel: "noopener noreferrer", "data-slot" => slot, "data-size" => "lg", "data-variant" => "default",
          class: "#{sidebar.css(:menu_button)} #{sidebar.menu_button_size(:lg)} cn-sidebar-menu-button-variant-default" }
      end

      def tile_classes = "flex aspect-square size-8 items-center justify-center rounded-lg bg-sidebar-primary text-sidebar-primary-foreground"
    end
  end
end
