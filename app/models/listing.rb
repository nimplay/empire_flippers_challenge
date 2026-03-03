class Listing < ApplicationRecord
  validates :listing_number, uniqueness: true
  scope :for_sale, -> { where(status: 'For Sale') }
end
