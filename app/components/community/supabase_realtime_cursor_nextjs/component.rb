# frozen_string_literal: true

module Community
  module SupabaseRealtimeCursorNextjs
    # Realtime cursors: every other person in a room sees your pointer as a
    # mouse-pointer arrow with your name in a pill, in a colour picked for
    # you, and you see theirs. It wraps the host's content (or sits alone on
    # the page); the cursors are fixed to the viewport, as in the original.
    #
    # The browser talks to Supabase Realtime's websocket directly (the
    # Phoenix protocol: phx_join, broadcast, presence, heartbeat), with no
    # Supabase JS client. Without url: and publishable_key: it opens no
    # connection; cursors: renders remote cursors on the server, an initial
    # state or a still.
    #
    # Adapted from Supabase UI's realtime-cursor-nextjs (Apache-2.0,
    # Copyright Supabase), https://github.com/supabase/supabase.
    #
    # @example A shared canvas
    #   <%= supabase_realtime_cursor_nextjs(room_name: "board-#{@board.id}", username: current_user.name,
    #         url: ENV["SUPABASE_URL"], publishable_key: ENV["SUPABASE_PUBLISHABLE_KEY"]) do %>
    #     <%= render @board %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :supabase_realtime_cursor_nextjs

      COLOR = /\A(#\h{3,8}|[a-z]+|(rgb|rgba|hsl|hsla|oklch|oklab)\([\d\s.,%\/a-z-]+\)|var\(--[\w-]+\))\z/i

      AGENT_RULES = [
        "username: comes from the host's current user on the server; room_name: names the channel everyone shares.",
        "url: and publishable_key: are the Supabase project URL and its publishable (anon) key; without both no connection opens.",
        "cursors: is server-rendered remote cursors, an array of { name:, color:, x:, y: } with x and y in viewport pixels.",
        "The cursors are aria-hidden decoration and never take pointer events."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--supabase-realtime-cursor-nextjs" do
            register
            value :room, from: :room_name
            value :username
            value :url, if: -> { url.present? }
            value :publishable_key, if: -> { publishable_key.present? }
            value :throttle, from: :throttle_ms
          end
        end
        on :layer do
          controller(:"community--supabase-realtime-cursor-nextjs") { target :layer }
        end
        on :template do
          controller(:"community--supabase-realtime-cursor-nextjs") { target :template }
        end
      end

      option :room_name, :string, required: true, doc: "The Realtime channel everyone in the room joins."
      option :username, :string, required: true, doc: "The name on your cursor, from the host's current user."
      option :url, :string, doc: "The Supabase project URL, https://<project>.supabase.co."
      option :publishable_key, :string, doc: "The project's publishable (anon) key."
      option :cursors, ActiveModel::Type::Value.new, default: [].freeze,
                       doc: "Remote cursors to render on the server: an array of { name:, color:, x:, y: } hashes (x, y in viewport pixels)."
      option :throttle_ms, :integer, default: 50, doc: "The least time between two broadcasts of your pointer, in milliseconds."

      part "supabase-realtime-cursor-nextjs", "The wrapper around the host's content; the controller rides here"
      part "supabase-realtime-cursor-nextjs-layer", "The aria-hidden layer the cursors render into"
      part "supabase-realtime-cursor-nextjs-cursor", "One remote cursor, fixed and moved by transform | states: data-user-id"
      part "supabase-realtime-cursor-nextjs-template", "The blank cursor the controller clones for a newcomer"
      part "supabase-realtime-cursor-nextjs-icon", "The cursor's mouse-pointer arrow"
      part "supabase-realtime-cursor-nextjs-name", "The name pill under the arrow"

      private

      def layer_attributes = element_attributes(:layer, { "aria-hidden" => "true" })

      def template_attributes = element_attributes(:template)

      def sample_cursors
        Array(cursors).each_with_index.map do |cursor, index|
          cursor = cursor.to_h.symbolize_keys
          cursor_tag(id: cursor[:id] || "server-#{index}", name: cursor[:name], color: cursor[:color],
                     x: cursor[:x].to_f, y: cursor[:y].to_f)
        end
      end

      def blank_cursor = cursor_tag(id: nil, name: "", color: nil, x: 0, y: 0)

      # One cursor: the arrow and the name pill. The colour is the user's own, a
      # custom property; anything that is not a plain CSS colour is dropped.
      def cursor_tag(id:, name:, color:, x:, y:)
        style = +"transform: translate(#{x}px, #{y}px);"
        style << " --supabase-realtime-cursor-nextjs-color: #{color};" if color.to_s.match?(COLOR)
        attributes = { "style" => style }
        attributes["data-user-id"] = id.to_s if id
        element_tag(:div, **element_attributes(:cursor, attributes)) do
          safe_join([
            render(Poetry::Ui::Icon::Component.new(name: :"mouse-pointer-2", class: css(:icon))),
            element_tag(:div, name.to_s, **element_attributes(:name))
          ])
        end
      end
    end
  end
end
