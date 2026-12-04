Rails.application.routes.draw do
  root "rooms#index"
  get "stats" => "stats#index"

  resources :rooms, only: %i[index create show update], param: :slug do
    member do
      post :reveal
      post :revote
      post :next_story
    end

    resources :participants, only: %i[create update destroy]
    resources :estimates, only: :destroy
    resource :vote, only: :update
    resource :timer, only: %i[create destroy]
    resource :facilitator, only: %i[create destroy]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
