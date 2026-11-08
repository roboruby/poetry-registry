# frozen_string_literal: true

module Community
  module MagicuiIconCloud
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Twenty numbered circles")
      end

      def icons
        render_component(label: "Developer tools") do |cloud|
          %i[code database server cloud terminal git-branch cpu globe rocket shield
             layers package bug wrench file-code box key lock zap blocks].each do |name|
            cloud.with_icon { embed(Poetry::Ui::Icon::Component.new(name: name)) }
          end
        end
      end
    end
  end
end
