require 'rails_helper'

RSpec.describe FetchListingsJob, type: :job do
  describe '#perform' do
    before do
      stub_request(:get, /api.empireflippers.com/)
        .to_return(
          status: 200,
          body: {
            data: {
              listings: [
                {
                  listing_number: 123,
                  listing_price: 50000,
                  summary: 'Test business',
                  listing_status: 'For Sale'
                }
              ]
            }
          }.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )

      allow(HubspotDealService).to receive(:create_or_update_deal_for_listing)
        .and_return(true)
    end

    it 'fetches listings from API and saves to database' do
      expect {
        FetchListingsJob.new.perform
      }.to change(Listing, :count).by(1)
    end

    it 'calls Hubspot service for For Sale listings' do
      expect(HubspotDealService).to receive(:create_or_update_deal_for_listing)
        .with(instance_of(Listing))

      FetchListingsJob.new.perform
    end
  end
end
