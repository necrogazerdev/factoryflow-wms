Rails.application.routes.draw do
  get "/healthz", to: proc { [200, { "Content-Type" => "text/plain" }, ["ok"]] }

  namespace :api do
    namespace :v1 do
      get "health", to: "health#show"
    end
  end
end
