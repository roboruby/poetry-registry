# frozen_string_literal: true

module Community
  module SupabaseRealtimeCursorNextjs
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(room_name: "preview-room", username: "Ada",
                         cursors: [ { name: "Grace", color: "hsl(200, 100%, 70%)", x: 80, y: 60 },
                                   { name: "Linus", color: "hsl(330, 100%, 70%)", x: 220, y: 140 } ])
      end

      def empty = render_component(room_name: "preview-room", username: "Ada")
    end
  end
end
