# frozen_string_literal: true

# Shoots the SaaS template's originals with the tools beside it, into
# OUT_DIR (default tmp/port_tools/neobrutalism/shots), by group: saas, the
# sections at 1280 and 390; states, the sections in their states (pricing
# monthly, an FAQ item open, the product tabs' other views and autoplay,
# the hero board after moves and a new issue); survey, the textarea, toast
# and spinner docs pages; open, the toasts open, three collapsed and
# hovered. With no group it runs all four. Run from the repository root:
#   bundle exec ruby script/port_tools/neobrutalism/shoot_all.rb [--out OUT_DIR] [saas|states|survey|open]...
require "fileutils"

args = ARGV.dup
bin = __dir__
shots = if (at = args.index("--out"))
  args.delete_at(at)
  args.delete_at(at) or abort "--out needs a folder"
else
  File.expand_path("../../../tmp/port_tools/neobrutalism/shots", __dir__)
end
FileUtils.mkdir_p(shots)
saas = "https://www.neobrutalism.dev/templates/saas"
groups = args.empty? ? %w[saas states survey open] : args

run = lambda do |*cmd|
  puts "+ #{cmd.join(" ")}"
  system("bundle", "exec", "ruby", *cmd) || warn("failed: #{cmd.join(" ")}")
end

sections = {
  "saas-hero" => "section@0", "saas-logos" => "section@1", "saas-product-tabs" => "section#product",
  "saas-how-it-works" => "section@4", "saas-pricing" => "section#pricing", "saas-testimonials" => "section@7",
  "saas-faq" => "section#faq"
}

if groups.include?("saas")
  [ 1280, 390 ].each do |w|
    sections.each { |name, sel| run.call("#{bin}/shoot.rb", saas, "#{shots}/#{name}-#{w}.png", w.to_s, sel) }
  end
end

if groups.include?("states")
  [ 1280, 390 ].each do |w|
    run.call("#{bin}/shoot.rb", saas, "#{shots}/saas-pricing-#{w}-monthly.png", w.to_s, "section#pricing",
             "click:section#pricing [role=switch]", "wait:0.5")
    run.call("#{bin}/shoot.rb", saas, "#{shots}/saas-faq-#{w}-open.png", w.to_s, "section#faq",
             "click:section#faq [data-slot=accordion-trigger]", "wait:0.6")
  end
  %w[analytics automations].each_with_index do |view, i|
    [ 1280, 390 ].each do |w|
      run.call("#{bin}/shoot.rb", saas, "#{shots}/saas-product-tabs-#{w}-#{view}.png", w.to_s, "section#product",
               "click:section#product [role=tab]:nth-child(#{i + 2})", "wait:0.8")
    end
  end
  run.call("#{bin}/shoot.rb", saas, "#{shots}/saas-product-tabs-1280-autoplay.png", "1280", "section#product", "wait:3",
           "dump:section#product [role=tab][data-active] span.origin-left")
  run.call("#{bin}/shoot.rb", saas, "#{shots}/saas-hero-1280-moved.png", "1280", "section@0",
           "click:section button[aria-label^='Move PLN-142']", "wait:0.4", "click:section button[aria-label^='Move PLN-128']", "wait:0.4")
  run.call("#{bin}/shoot.rb", saas, "#{shots}/saas-hero-1280-new.png", "1280", "section@0",
           "click:section button.border-dashed", "wait:0.4")
end

if groups.include?("survey")
  %w[textarea toast spinner].each do |item|
    [ 1280, 390 ].each { |w| run.call("#{bin}/survey.rb", item, w.to_s, shots) }
  end
end

if groups.include?("open")
  [ 1280, 390 ].each do |w|
    run.call("#{bin}/open_shot.rb", "toast", "0", w.to_s, "#{shots}/toast-open-#{w}", "click:-", "wait:1")
  end
  run.call("#{bin}/open_shot.rb", "toast", "0", "1280", "#{shots}/toast-open-1280-three", "click:-", "wait:0.3", "click:-", "wait:0.3", "click:-", "wait:1")
  run.call("#{bin}/open_shot.rb", "toast", "0", "1280", "#{shots}/toast-open-1280-three-hover", "click:-", "wait:0.3", "click:-", "wait:0.3", "click:-", "wait:0.6",
           "hover:[data-slot=toast]", "wait:1")
end
