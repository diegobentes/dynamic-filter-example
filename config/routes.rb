Rails.application.routes.draw do
  root "hotels#index"

  get "up" => "rails/health#show", as: :rails_health_check

  resources :hotels do
    resources :rooms, except: [:show]
    resources :reservations do
      resources :guests, except: [:show]
      member do
        patch :assign_rooms
      end
    end
  end
end
