# frozen_string_literal: true

# What the pilot host's cache holds before any demo is drawn. An item
# whose component asks an outside service as it renders, and keeps the
# answer in Rails.cache, says in registry/items/<name>/cache.json what
# the cache holds for its demo: each key as the component makes it, with
# the answer as it was saved. Its demo is then drawn from the saved
# answer on every machine, so no proof waits on the service, and none
# fails when the service refuses whoever asks. An app never receives the
# file.
#
# The entries are written with no end to how long they are kept, once the
# host has started, in every process that loads it: the server a browser
# asks, a task, and the pages drawn with no browser. A file that is not
# JSON stops the host as it starts.
Rails.application.config.after_initialize do
  Rails.root.glob("registry/items/*/cache.json").sort.each do |file|
    JSON.parse(file.read).each { |key, kept| Rails.cache.write(key, kept) }
  end
end
