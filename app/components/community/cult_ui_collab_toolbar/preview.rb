# frozen_string_literal: true

module Community
  module CultUiCollabToolbar
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          groups: [ %i[phone desktop chat], :avatars, %i[upload menu] ],
          avatars: [ { name: "Ada Lovelace" }, { name: "Grace Hopper" }, { name: "Alan Turing" } ]
        )
      end
    end
  end
end
