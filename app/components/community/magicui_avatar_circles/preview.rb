# frozen_string_literal: true

module Community
  module MagicuiAvatarCircles
    class Preview < Poetry::Core::Preview::Base
      PEOPLE = [
        { image_url: "https://avatars.githubusercontent.com/u/16860528", profile_url: "https://github.com/dillionverma" },
        { image_url: "https://avatars.githubusercontent.com/u/20110627", profile_url: "https://github.com/tomonarifeehan" },
        { image_url: "https://avatars.githubusercontent.com/u/106103625", profile_url: "https://github.com/BankkRoll" }
      ].freeze

      def default = render_component(people: PEOPLE, num_people: 99)
      def without_count = render_component(people: PEOPLE)
    end
  end
end
