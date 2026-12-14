# frozen_string_literal: true

# Shoots every docs example of each item on its preview route at 1280 and
# 390, light and dark, into
# tmp/port_tools/reui/shots/<item>-<width>-<scheme>-N.png, N the
# example's index in tmp/port_tools/reui/<item>-order.txt (run
# fetch_previews.rb first). One browser per item and width. Run from the
# repository root:
#   bundle exec ruby script/port_tools/reui/shoot_frames.rb ITEM...
require "ferrum"
require "json"
require "fileutils"

root = File.expand_path("../../../tmp/port_tools/reui", __dir__)
abort "usage: shoot_frames.rb ITEM..." if ARGV.empty?
FileUtils.mkdir_p(File.join(root, "shots"))
ARGV.each do |item|
  order = File.readlines(File.join(root, "#{item}-order.txt"), chomp: true).map { _1.split("\t") }
  [ 1280, 390 ].each do |width|
    browser = Ferrum::Browser.new(window_size: [ width, 900 ], timeout: 60, process_timeout: 60)
    begin
      page = browser.create_page
      page.resize(width: width, height: 900)
      %w[light dark].each do |scheme|
        order.each do |idx, _head, name|
          page.go_to("https://reui.io/preview/radix/example/#{name}?base=base&style=nova&font=inter&fontHeading=inherit&iconLibrary=lucide")
          page.evaluate("localStorage.setItem('theme', #{scheme.to_json})")
          page.refresh
          sleep 2.5
          page.screenshot(path: File.join(root, "shots/#{item}-#{width}-#{scheme}-#{idx}.png"), full: true)
        rescue StandardError => e
          puts "#{item} #{name} #{width} #{scheme}: #{e.class} #{e.message[0, 120]}"
        end
      end
      puts "#{item} #{width}: #{order.size} examples x 2 schemes"
      $stdout.flush
    ensure
      browser.quit
    end
  end
end
