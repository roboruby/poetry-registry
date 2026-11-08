# frozen_string_literal: true

module Community
  module SupabaseCurrentUserAvatarNextjs
    # The current user's avatar: their photo over an initials fallback. The
    # Next.js original reads full_name and avatar_url from the Supabase
    # session in the browser; here the host passes the name and image URL in
    # and the avatar renders on the server. Initials are the first letter of
    # each word of the name, uppercased, or "?" when there is no name.
    #
    # Adapted from Supabase UI's current-user-avatar-nextjs (Apache-2.0,
    # Copyright Supabase), https://github.com/supabase/supabase. The
    # Supabase client and session hooks are not part of the port.
    #
    # @example From a signed-in user
    #   <%= supabase_current_user_avatar_nextjs(name: current_user.name, src: current_user.avatar_url) %>
    class Component < Poetry::Core::Component
      helper :supabase_current_user_avatar_nextjs

      AGENT_RULES = [
        "name: and src: come from the host's current user; the component never talks to Supabase.",
        "Avatar images are never bundled: pass an image URL."
      ].freeze

      option :name, :string, doc: "The user's full name; its words give the initials."
      option :src, :string, doc: "The user's avatar image URL; without it only the initials show."
      option :size, :symbol, default: :default, doc: "The avatar's diameter: default, sm or lg."

      part "supabase-current-user-avatar-nextjs", "The wrapper around the avatar"

      private

      def initials
        letters = name.to_s.split.filter_map { it[0] }.join.upcase
        letters.presence || "?"
      end

      def label = name.presence
    end
  end
end
