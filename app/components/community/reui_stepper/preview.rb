# frozen_string_literal: true

module Community
  module ReuiStepper
    class Preview < Poetry::Core::Preview::Base
      STEPS = [ "Account", "Profile", "Review" ].freeze

      def default
        render_component(value: 2, class: "max-w-md space-y-8") { |stepper| numbered(stepper) }
      end

      def titled
        render_component(value: 2, class: "max-w-md space-y-8",
                         indicators: { completed: :check, loading: :"loader-circle" }) { |stepper| titled_steps(stepper) }
      end

      def vertical
        render_component(value: 2, orientation: :vertical, class: "w-auto") { |stepper| numbered(stepper) }
      end

      private

      def numbered(stepper)
        safe_join([
                    stepper.nav do
                      safe_join(STEPS.each_with_index.map do |_, index|
                        step = index + 1
                        stepper.item(step: step) do
                          parts = [ stepper.trigger { stepper.indicator { step.to_s } } ]
                          parts << stepper.separator(class: "group-data-[state=completed]/step:bg-primary") if step < STEPS.size
                          safe_join(parts)
                        end
                      end)
                    end,
                    panels(stepper)
                  ])
      end

      def titled_steps(stepper)
        safe_join([
                    stepper.nav do
                      safe_join(STEPS.each_with_index.map do |title, index|
                        stepper.item(step: index + 1, class: "relative flex-1 items-start") do
                          stepper.trigger(class: "flex flex-col gap-2.5") do
                            safe_join([ stepper.indicator { (index + 1).to_s }, stepper.title { title } ])
                          end
                        end
                      end)
                    end,
                    panels(stepper)
                  ])
      end

      def panels(stepper)
        stepper.panel(class: "text-sm") do
          safe_join(STEPS.each_with_index.map do |title, index|
            stepper.step_content(value: index + 1, class: "flex items-center justify-center") { "#{title} content" }
          end)
        end
      end
    end
  end
end
