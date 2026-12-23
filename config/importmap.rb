# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin_all_from "app/javascript/islands", under: "islands", preload: false

# yrby. One pin per shared module, so the page loads one copy of each; none
# preloaded, so a page without a collaborative island fetches none of them.
pin "yrby-client", to: "yrby/yrby-client.js", preload: false
pin "yrby-client/element", to: "yrby/yrby-client.js", preload: false
pin "yjs", to: "yrby/yjs.js", preload: false
pin "@rails/actioncable", to: "actioncable.esm.js", preload: false
pin_all_from "app/javascript/community", under: "community", preload: false
