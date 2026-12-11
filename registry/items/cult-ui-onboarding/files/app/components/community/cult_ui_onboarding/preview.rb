# frozen_string_literal: true

module Community
  module CultUiOnboarding
    class Preview < Poetry::Core::Preview::Base
      IMAGES = %w[source-code skills nextjs tip1].to_h { [ _1, "https://www.cult-ui.com/component-images/onboarding/onboarding-#{_1}.png" ] }.freeze

      # Three steps: features, two questions, tips.
      def default
        render_component(id: "onboarding-preview") do |onboarding|
          onboarding.with_step(title: "Welcome", description: "What you can do here") do
            onboarding.feature_carousel([
              { icon: :"code-xml", title: "Read the code", description: "Every pattern's source.", image: IMAGES["source-code"] },
              { icon: :download, title: "Download it", description: "A working app to run.", image: IMAGES["nextjs"] }
            ])
          end
          onboarding.with_step(title: "About you", description: "So we can tailor it") do
            onboarding.questions([
              { title: "What do you do?", name: "preview-role", label: "Select your role",
                choices: [ { value: "design", label: "Design", icon: :palette }, { value: "code", label: "Code", icon: :"code-xml" } ] },
              { title: "What do you want?", name: "preview-goal", label: "Select your goal", required: true,
                choices: [ { value: "learn", label: "Learn" }, { value: "ship", label: "Ship" } ] }
            ])
          end
          onboarding.with_step(title: "Ready", description: "A few tips") do
            onboarding.tips([ "Start small.", "Ship often." ], image: IMAGES["tip1"], alt: "Onboarding")
          end
        end
      end

      # Pills for the indicator, opened on the second step with a plain
      # choice group that Next waits for.
      def pills
        render_component(id: "onboarding-pills", indicator: :pills, step: 2, complete_label: "Finish") do |onboarding|
          onboarding.with_step(title: "Hello") { "Welcome aboard." }
          onboarding.with_step(title: "Plan", description: "Pick one") do
            onboarding.choice_group(name: "preview-plan", label: "Select a plan", required: true, columns: 3,
                                    choices: [ { value: "free", label: "Free" }, { value: "team", label: "Team" },
                                               { value: "pro", label: "Pro", icon: :rocket } ])
          end
          onboarding.with_step(title: "Done") { "All set." }
        end
      end
    end
  end
end
