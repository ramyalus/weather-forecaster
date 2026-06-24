# app/controllers/forecasts_controller.rb
class ForecastsController < ApplicationController
  def new
    @address = params[:address]
    
    # If an address query parameters is present, fetch data on load
    if @address.present?
      @result = WeatherService.new(@address).fetch_forecast
      
      if @result[:error]
        flash.now[:alert] = @result[:error]
      end
    end
  end

  def create
    # Capture the address parameter and pass it into the URL query line
    redirect_to root_path(address: params[:address])
  end
end