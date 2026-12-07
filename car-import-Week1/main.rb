require_relative "lib/car_importer"

importer = CarImporter.new

begin
    importer.import_dealers_from_csv("data/dealers.csv")
    importer.import_cars_from_csv("data/cars.csv")
    puts "Average price per make:"
    importer.average_price_per_make
    puts "\nDealers without cars:"
    importer.dealers_without_cars
ensure
    importer.close
end