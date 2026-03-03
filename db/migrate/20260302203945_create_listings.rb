class CreateListings < ActiveRecord::Migration[8.1]
  def change
    create_table :listings do |t|
      t.integer :listing_number
      t.decimal :listing_price
      t.text :summary
      t.string :status
      t.text :raw_data

      t.timestamps
    end
  end
end
