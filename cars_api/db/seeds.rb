# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

require 'csv'

CSV.foreach('db/data/dealers.csv', headers: true) do |row|
    Dealer.find_or_create_by!(id: row['id']) do |dealer|
        dealer.name = row['name']
    end
end
CSV.foreach('db/data/cars.csv', headers: true) do |row|
    Car.find_or_create_by!(id: row['id']) do |car|
        car.make = row['make']
        car.model = row['model']
        car.price = row['price'].to_f
        car.dealer_id = row['dealer_id']
    end
end
ActiveRecord::Base.connection.reset_pk_sequence!("dealers")
ActiveRecord::Base.connection.reset_pk_sequence!("cars")