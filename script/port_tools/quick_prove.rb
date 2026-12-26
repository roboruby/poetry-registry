# frozen_string_literal: true

# A quick proof of the named items ALONE, without the items that build on
# them: the steps script/prove runs for a named item under --refresh --tidy
# (build, poetry:add --force, rubocop -a, shots, rules, poetry:check, probe,
# axe, saved), on one pilot host. It writes no proof record. The final
# `script/prove --refresh --tidy --install` over everything a change touched
# is still the proof of record; this is the loop for a fix whose own prove
# would carry dozens of dependents. It works on the repository it sits in,
# with that repository's bundle and scripts; run one at a time, never beside
# a script/prove in the same repository.
#   ruby script/port_tools/quick_prove.rb NAME [NAME ...]
root = File.expand_path("../..", __dir__)
require_relative "../pilot"
require_relative "../catalog"
require "open3"
require "bundler"

names = ARGV.dup
abort "usage: quick_prove.rb NAME [NAME ...]" if names.empty?
unknown = names - Catalog.names
abort "no item named #{unknown.join(", ")}" if unknown.any?

$stdout.sync = true
outside = Bundler.unbundled_env
failed = []
step = lambda do |gate, *command, env: {}|
  started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  output, result = Open3.capture2e(outside.merge(env), *command, chdir: root, stdin_data: "", unsetenv_others: true)
  seconds = (Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).round
  puts "#{result.success? ? "pass" : "FAIL"}  #{gate.ljust(8)}#{seconds.to_s.rjust(5)} s  #{output.lines.last.to_s.strip[0, 120]}"
  unless result.success?
    puts output.lines.last(30).map { "        #{_1}" }
    failed << gate
  end
  result.success?
end

jsons = names.map { "./public/r/#{_1}.json" }
# The first build fails while the pilot host is behind the item ("differs"),
# which poetry:add then mends: it is not counted, as script/prove's is not.
step.("build", "script/build_registry", *names)
failed.delete("build")
step.("add", "bin/rails", "g", "poetry:add", *jsons, "--force") or abort "add failed"
ruby = names.flat_map { |name| Catalog.files(name).select { _1.end_with?(".rb") }.flat_map { [ File.join("registry/items", name, "files", _1), _1 ] } }
ruby = ruby.select { File.file?(File.join(root, _1)) }
if ruby.any?
  step.("tidy", "bin/rubocop", "-a", "--format", "quiet", *ruby)
  step.("build", "script/build_registry", *names)
  step.("add", "bin/rails", "g", "poetry:add", *jsons, "--force") or abort "add failed"
end
step.("build", "script/build_registry", *names) or abort "build failed"

pilot = { "PILOT_HOST" => Pilot.boot(threads: 8) }
step.("shots", "script/screenshot_registry", *names, env: pilot)
step.("build", "script/build_registry", *names)
step.("rules", "script/check_registry", *names)
swept = names.flat_map { Catalog.files(_1) }.select { _1.match?(%r{\Aapp/(views|components)/.+\.html\.erb\z|\Aapp/.+\.rb\z}) && File.file?(File.join(root, _1)) }
step.("check", "bin/rails", "poetry:check[#{swept.join(",")}]") if swept.any?
probed = names.select { File.file?(File.join(Catalog::ITEMS, _1, "probe.rb")) }
# The three that only look at a page go beside each other.
[ (-> { step.("probe", "script/probe", *probed, env: pilot) } if probed.any?),
  -> { step.("axe", "script/axe_registry", "--jobs", "2", *names, env: pilot) },
  -> { step.("saved", "script/export_demos", "--jobs", "2", "--only", *names, env: pilot) } ].compact.map { Thread.new(&_1) }.each(&:join)

puts(failed.empty? ? "quick proof passed: #{names.join(", ")} (alone, no dependents)" : "quick proof FAILED (#{failed.uniq.join(", ")}): #{names.join(", ")}")
exit(failed.empty? ? 0 : 1)
