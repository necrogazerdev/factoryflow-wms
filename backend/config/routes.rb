Rails.application.routes.draw do
  get "/healthz", to: proc { [200, { "Content-Type" => "text/plain" }, ["ok"]] }

  namespace :api do
    namespace :v1 do
      get "health", to: "health#show"

      resources :units
      resources :item_categories
      resources :suppliers
      resources :warehouses
      resources :locations
      resources :items
    end
  end
end
