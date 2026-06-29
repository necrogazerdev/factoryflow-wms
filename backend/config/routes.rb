Rails.application.routes.draw do
  get "/healthz", to: proc { [200, { "Content-Type" => "text/plain" }, ["ok"]] }

  namespace :api do
    namespace :v1 do
      get "health", to: "health#show"
      get "dashboard/summary", to: "dashboard#summary"

      resources :units
      resources :item_categories
      resources :suppliers
      resources :warehouses
      resources :locations
      resources :items

      resources :receivings do
        member do
          post :submit
          post :cancel
        end
      end

      resources :receiving_items, only: [:index, :show, :create, :update, :destroy] do
        collection do
          get :put_away_queue
        end

        member do
          post :incoming_qc
          post :put_away
        end
      end

      resources :quality_checks, only: [:index, :show]
      resources :inventories, only: [:index, :show]
      resources :stock_movements, only: [:index, :show]
      resources :recipes
      resources :production_requests do
        member do
          post :recalculate
          post :approve
          post :cancel
        end
      end

      resources :material_issues do
        collection do
          get :issue_queue
        end

        member do
          post :issue
          post :cancel
        end
      end

      resources :production_batches, only: [:index, :show] do
        member do
          post :start
          post :complete_production
          post :cancel
        end
      end

      resources :finished_goods_receipts, only: [:index, :show] do
        member do
          post :final_qc
          post :cancel
        end
      end

      resources :delivery_orders do
        member do
          post :reserve
          post :ship
          post :cancel
        end
      end

    end
  end
end
