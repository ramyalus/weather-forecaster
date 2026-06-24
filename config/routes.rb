Rails.application.routes.draw do
  root 'forecasts#new'
  resources :forecasts, only: [:new, :create]
  
  # Catch browser refreshes on the forecasts endpoint and redirect to home
  get '/forecasts', to: 'forecasts#new'
end
