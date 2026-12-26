# frozen_string_literal: true

# A plain file server for the saved demos (script/export_demos writes
# them into tmp/demos), to see them framed by a docs site on this
# machine. DEMOS names another directory.
#
#   bundle exec rackup demos.ru -p 4120 -o 127.0.0.1 -D -P tmp/pids/demos.pid
require "rack/static"

use Rack::Static, urls: [ "" ], root: ENV.fetch("DEMOS", File.expand_path("tmp/demos", __dir__)), index: "index.html", cascade: true
run ->(_env) { [ 404, { "content-type" => "text/plain" }, [ "not found" ] ] }
