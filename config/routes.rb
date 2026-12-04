Rails.application.routes.draw do
  root "rooms#index"

  resources :rooms, only: %i[index create show update], param: :slug do
    member do
      post :reveal
      post :new_round
    end

    resources :participants, only: %i[create update destroy]
    resource :vote, only: :update
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
