# frozen_string_literal: true

module Community
  module MagicuiTweetCard
    class Preview < Poetry::Core::Preview::Base
      TWEET = {
        name: "Dillion",
        screen_name: "dillionverma",
        verified: true,
        avatar_src: "https://pbs.twimg.com/profile_images/1902402394475880448/w8lUXnEe_normal.jpg",
        url: "https://x.com/dillionverma/status/1668408059125702661",
        text: "Companies spend $30,000+ and several weeks to build beautiful landing pages like @linear, @wopehq  and @reflectnotes \n\n✨I built @reactjs + @tailwindcss components for you to do the same in hours, starting at just $29 \n\nPre-order link + demo below 👇\n\n#buildinpublic @buildspace"
      }.freeze

      def default = render_component(**TWEET)

      # The video's thumbnail stands in as a photo: X's video host refuses browsers.
      def with_photo
        render_component(**TWEET, photos: [ { url: "https://pbs.twimg.com/ext_tw_video_thumb/1668388166598787079/pu/img/mA7mfmJyXKLcGmo_.jpg", width: 1920, height: 1080 } ])
      end

      def not_found = render_component
    end
  end
end
