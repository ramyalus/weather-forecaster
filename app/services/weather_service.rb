# app/services/weather_service.rb
class WeatherService
  include HTTParty

  CACHE_EXPIRY = 30.minutes

  def initialize(address)
    @address = address
    # Dynamically set the base URI per instance or fallback safely
    @base_url = ENV.fetch('OPEN_WEATHER_BASE_URL', 'https://api.openweathermap.org/data/2.5')
  end

  def fetch_forecast
    geo_data = Geocoder.search(@address).first
    return { error: "Provided address could not be resolved." } if geo_data.nil?

    lat = geo_data.latitude
    lon = geo_data.longitude
    zip_code = geo_data.postal_code || "geo_coords_#{lat.round(2)}_#{lon.round(2)}"

    from_cache = true
    raw_payload = Rails.cache.fetch("openweather/#{zip_code}", expires_in: CACHE_EXPIRY) do
      from_cache = false
      execute_network_request(lat, lon)
    end

    return { error: "Weather data currently unavailable." } if raw_payload.nil?

    process_weather_data(raw_payload, from_cache, geo_data.address)
  end

  private

  def execute_network_request(lat, lon)
    api_key = ENV['OPEN_WEATHER_API_KEY']
    
    if api_key.blank?
      Rails.logger.error "MISSING CONFIGURATION: OPEN_WEATHER_API_KEY environment variable is not set."
      return nil
    end

    options = {
      query: {
        lat: lat,
        lon: lon,
        units: 'imperial',
        appid: api_key
      }
    }

    # Construct the full URL using our configured instance variable
    full_url = "#{@base_url}/forecast"
    response = self.class.get(full_url, options)

    if response.success?
      response.parsed_response
    else
      Rails.logger.error "OpenWeather API Error Status: #{response.code}"
      nil
    end
  rescue StandardError => e
    Rails.logger.error "WeatherService Network Error: #{e.message}"
    nil
  end

  def process_weather_data(payload, from_cache, resolved_address)
    list = payload['list']
    current_item = list.first
    temps = list.take(8).map { |f| f.dig('main', 'temp') } # Next 24 hours

    # FIX: Use each_slice(8) or select with index to bypass the undefined 'step' method error on raw arrays
    extended_forecast = list.each_slice(8).take(4).map do |day_slice|
      snapshot = day_slice.first
      {
        time: Time.at(snapshot['dt']).strftime('%A, %b %d'),
        temp: snapshot.dig('main', 'temp'),
        desc: snapshot.dig('weather', 0, 'description')&.titleize
      }
    end

    {
      from_cache: from_cache,
      resolved_address: resolved_address,
      current_temp: current_item.dig('main', 'temp'),
      high_temp: temps.max,
      low_temp: temps.min,
      humidity: current_item.dig('main', 'humidity'),
      pressure: current_item.dig('main', 'pressure'),
      wind_speed: current_item.dig('wind', 'speed'),
      extended_forecast: extended_forecast
    }
  end
end