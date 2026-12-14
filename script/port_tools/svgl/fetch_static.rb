# frozen_string_literal: true

# Fetches the static SVG svgl.app serves for each drawing of each svgl
# item (the file its API route or wordmark names) into
# tmp/port_tools/svgl/static/<item>/<file>.svg (or SVGL_STATIC), where
# generate.rb --colour reads them. A file already there is kept. Plain
# user agent, one request at a time, a pause between requests; progress
# goes to colour-progress.log and the misses to fetch-failed.txt beside
# the folder. With no ITEM, every item in generate.rb's SOURCES.
#   ruby script/port_tools/svgl/fetch_static.rb [ITEM...]
require_relative "generate"
require "net/http"
require "uri"

SKIP = %w[developer-student-club open-webui powertoys].freeze
PAUSE = 0.35
LOG = File.join(SvglGenerate::CACHE, "colour-progress.log")
FAILED = File.join(SvglGenerate::CACHE, "fetch-failed.txt")

FileUtils.mkdir_p(SvglGenerate::CACHE)

def log(line)
  File.open(LOG, "a") { _1.puts "#{Time.now.strftime("%Y-%m-%d %H:%M:%S")} #{line}" }
end

def get(url, tries = 3)
  # svgl's API spells two URLs "https://svgl.applibrary/..." (soundcloud, trpc).
  uri = URI(url.sub(%r{\Ahttps://svgl\.applibrary/}, "https://svgl.app/library/"))
  tries.times do |n|
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 15, read_timeout: 30) do |http|
      http.get(uri.request_uri, "User-Agent" => "Mozilla/5.0", "Accept" => "image/svg+xml,*/*")
    end
    body = response.body.to_s.dup.force_encoding("UTF-8")
    return body if response.is_a?(Net::HTTPSuccess) && body.match?(/<svg[\s>]/) && !body.lstrip.downcase.start_with?("<!doctype html")

    return nil if response.code.to_i == 404 || (response.is_a?(Net::HTTPSuccess) && n == tries - 1)

    sleep(2 * (n + 1))
  rescue StandardError
    sleep(2 * (n + 1))
  end
  nil
end

SvglGenerate.load_naming
items = ARGV.any? ? ARGV : Dir[File.join(SvglGenerate::SOURCES, "*.json")].map { File.basename(_1, ".json") }.sort - SKIP
wanted = items.flat_map do |item|
  port = SvglGenerate::Item.new(item)
  port.drawings.values.map { |d| [ item, d[:url], port.static_path(d[:url]) ] }.uniq
rescue SvglGenerate::Unsupported => e
  warn "#{item}: #{e.message}"
  []
end
todo = wanted.reject { File.file?(_1[2]) && File.size(_1[2]).positive? }
log "fetch started: #{wanted.size} files for #{items.size} items, #{todo.size} to fetch"
failed = []
todo.each_with_index do |(item, url, target), n|
  body = get(url)
  if body
    FileUtils.mkdir_p(File.dirname(target))
    File.write(target, body)
  else
    failed << "#{item} #{url}"
  end
  log "fetched #{n + 1} of #{todo.size}" if ((n + 1) % 100).zero?
  sleep PAUSE
end
File.write(FAILED, failed.map { "#{_1}\n" }.join)
log "fetched #{todo.size - failed.size} of #{todo.size} (#{failed.size} failed, listed in fetch-failed.txt); " \
    "#{wanted.size - todo.size} were there"
puts "fetched #{todo.size - failed.size} of #{todo.size}, #{failed.size} failed"
