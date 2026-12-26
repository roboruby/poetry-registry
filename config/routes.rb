Rails.application.routes.draw do
  mount Poetry::Ui::Engine => "/poetry" # llms.txt + llms-full.txt (agent-facing docs)
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "pilot#index"
  # One item's demo alone, the page its screenshot is taken from.
  get "items/:name" => "pilot#show", as: :item, constraints: { name: /[a-z0-9]+(-[a-z0-9]+)*/ }
  # An item's collaborative page, for its probe: the item on one shared document.
  get "items/:name/together" => "pilot#together", constraints: { name: /[a-z0-9]+(-[a-z0-9]+)*/ }
  # A demo's own form, answered: the demo is rendered again with the request in reach. A path of
  # its own, so that no other item's page is one a write reaches.
  patch "items/:name/move" => "pilot#move", constraints: { name: /[a-z0-9]+(-[a-z0-9]+)*/ }
end
