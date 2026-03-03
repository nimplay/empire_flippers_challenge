class FetchListingsJob < ApplicationJob
  queue_as :default

  def perform
    puts "🔄 Starting fetch of listings..."

    response = HTTParty.get("https://api.empireflippers.com/api/v1/listings/list?listing_status=For%20Sale&limit=100")

    if response.success?
      parsed = response.parsed_response
      listings_data = parsed.dig("data", "listings") || []

      puts "✅ API: #{listings_data.count} listings found"

      listings_data.each do |data|
        listing = Listing.find_or_initialize_by(listing_number: data["listing_number"])
        listing.assign_attributes(
          listing_price: data["listing_price"],
          status: data["listing_status"] || "For Sale",
          raw_data: data
        )

        if listing.new_record?
          listing.save!
          puts "  ➕ Created ##{data['listing_number']}"
        elsif listing.changed?
          listing.save!
          puts "  📝 Updated ##{data['listing_number']}"
        end

        if listing.status == "For Sale"
          HubspotDealService.create_or_update_deal_for_listing(listing)
        end
      end

      puts "✅ Total in DB: #{Listing.count}"
    else
      puts "❌ API Error: #{response.code}"
    end
  end
end
