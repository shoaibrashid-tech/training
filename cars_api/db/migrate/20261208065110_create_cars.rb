class CreateCars < ActiveRecord::Migration[8.0]
  def change
    create_table :cars do |t|
      t.string :make, null: false
      t.string :model, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.references :dealer, null: false, foreign_key: true
      t.timestamps

      t.index [:make, :model]
    end
  end
end
