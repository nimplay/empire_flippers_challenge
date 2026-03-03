class ApplicationController < ActionController::Base
   # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

   def index
    response = HTTParty.get("https://api.empireflippers.com/api/v1/listings/list?listing_status=For%20Sale&limit=5")

    if response.success?
      @raw_response = response.parsed_response

      if @raw_response.is_a?(Hash)
        @listings = @raw_response["data"] || @raw_response["listings"] || @raw_response.first
        @meta = @raw_response.except("data", "listings")
      else
        @listings = []
        @meta = {}
      end

      @listings = [@listings] unless @listings.is_a?(Array)

      puts "✅ API OK: #{@listings.count} listings encontrados"
    else
      @listings = []
      @meta = {}
      @raw_response = { error: "API Error: #{response.code}" }
      puts "❌ API Error: #{response.code}"
    end
  end

  def get_data
    url = "https://api.empireflippers.com/api/v1/ef-config"
    response = HTTParty.get(url)

    if response.success?
      @config_data = response.parsed_response
      render json: @config_data
    else
      render json: { error: "Could not load config" }, status: :error
    end
  end

  def listings_api
    response = HTTParty.get("https://api.empireflippers.com/api/v1/listings/list?limit=5")
    render json: response.parsed_response
  end
end
