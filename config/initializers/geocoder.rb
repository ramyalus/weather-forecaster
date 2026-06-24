# config/initializers/geocoder.rb
Geocoder.configure(
  # Street geocoding service
  lookup: :nominatim,

  # IP address geocoding service
  ip_lookup: :ipinfo_io,

  # Use HTTPS requests
  use_https: true,

  # HTTP lookup timeout in seconds (default 3)
  timeout: 5,

  # OpenStreetMap/Nominatim requires a specific User-Agent identifying your application
  http_headers: { 
    "User-Agent" => "WeatherForecasterAssignmentApp/1.0 (contact: ramya20lu@gmail.com)" 
  }
)