# frozen_string_literal: true

module Community
  module SupabaseRealtimeAvatarStackNextjs
    # An overlapping stack of the people in a room: each avatar names its
    # person in a tooltip on hover and focus, and past max_avatars a "+N"
    # avatar lists the rest in its tooltip. The server renders the stack
    # from avatars: (the host's known room members, current user first).
    # Given a Supabase project URL, publishable key and room name, a
    # Stimulus controller joins Realtime presence over its websocket,
    # tracks the first avatar as the current user and re-renders the stack
    # on every presence sync; without them it opens no connection and the
    # server-rendered stack is the finished state.
    #
    # Adapted from Supabase UI's realtime-avatar-stack-nextjs (Apache-2.0,
    # Copyright Supabase), https://github.com/supabase/supabase. The
    # Supabase JS client is not part of the port: the controller speaks
    # Realtime's Phoenix protocol directly.
    #
    # @example The people on a document page
    #   <%= supabase_realtime_avatar_stack_nextjs(
    #         avatars: [{ name: current_user.name, image: current_user.avatar_url }, *@editors],
    #         room_name: "doc-#{@doc.id}", supabase_url: ENV["SUPABASE_URL"],
    #         supabase_key: ENV["SUPABASE_PUBLISHABLE_KEY"]) %>
    class Component < Poetry::Core::Component
      helper :supabase_realtime_avatar_stack_nextjs

      ORIENTATIONS = %i[vertical horizontal].freeze

      AGENT_RULES = [
        "avatars: are hashes with name: and image:, the current user first; the server renders them.",
        "orientation: keeps the original's naming: vertical lays the stack out in a row, horizontal in a column.",
        "Presence needs all of supabase_url:, supabase_key: (the publishable key) and room_name:; " \
        "without them no connection opens."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--supabase-realtime-avatar-stack-nextjs" do
            register if: :realtime?
            value :url, from: :supabase_url, if: :realtime?
            value :key, from: :supabase_key, if: :realtime?
            value :room, from: :room_name, if: :realtime?
            value :max, from: :max_avatars, if: :realtime?
            value :name, from: :own_name, if: :realtime?
            value :image, from: :own_image, if: :realtime?
            action :morphed, on: :"turbo:morph-element", if: :realtime?
          end
        end
        on :list do
          controller :"community--supabase-realtime-avatar-stack-nextjs" do
            target :list, if: :realtime?
          end
        end
        on :avatar_template do
          controller :"community--supabase-realtime-avatar-stack-nextjs" do
            target :avatar_template, if: :realtime?
          end
        end
        on :overflow_template do
          controller :"community--supabase-realtime-avatar-stack-nextjs" do
            target :overflow_template, if: :realtime?
          end
        end
      end

      option :avatars, ActiveModel::Type::Value.new, default: [],
                                                     doc: "The people in the room, current user first: hashes with name: and image:."
      option :max_avatars, :integer, default: 3, doc: "How many avatars show before the \"+N\" avatar."
      option :orientation, :symbol, default: :vertical,
                                    doc: "vertical lays the stack out in a row, horizontal in a column (the original's naming)."
      option :size, :symbol, default: :lg, doc: "Each avatar's diameter: lg (the original's 40px, which its -space-x-4 overlap is set for), default or sm."
      option :room_name, :string, doc: "The Realtime channel the presence room joins."
      option :supabase_url, :string, doc: "The project URL, https://<project>.supabase.co; turns presence on."
      option :supabase_key, :string, doc: "The project's publishable (anon) key; turns presence on."

      validates :orientation, inclusion: { in: ORIENTATIONS }

      part "supabase-realtime-avatar-stack-nextjs", "The stack's root", states: {
        "data-orientation" => { condition: "always - the resolved orientation", values: ORIENTATIONS.map(&:to_s) }
      }
      part "supabase-realtime-avatar-stack-nextjs-list", "The overlapping avatars, each a tooltip whose focusable trigger wraps the avatar (data-overflow on the \"+N\" one); the controller re-renders it"

      def root_attributes
        super("data-orientation" => orientation)
      end

      private

      def people
        Array(avatars).map do |avatar|
          avatar = avatar.to_h.transform_keys(&:to_sym)
          { name: avatar[:name].to_s, image: avatar[:image].presence }
        end
      end

      def shown = people.first(max_avatars)

      def hidden = people.drop(max_avatars)

      def realtime? = supabase_url.present? && supabase_key.present? && room_name.present?

      def own_name = people.first&.dig(:name).to_s

      def own_image = people.first&.dig(:image).to_s

      def overflow_label(count)
        t("community.supabase_realtime_avatar_stack_nextjs.more", count:, default: "%{count} more")
      end
    end
  end
end
