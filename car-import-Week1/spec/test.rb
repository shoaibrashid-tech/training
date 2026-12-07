require_relative "../lib/car_importer"

RSpec.describe CarImporter do
  before do
    File.delete("test.db") if File.exist?("test.db")
    @importer = CarImporter.new(db_path: "test.db")
  end

  after do
    @importer.close
    File.delete("test.db") if File.exist?("test.db")
    File.delete("test_dealers.csv") if File.exist?("test_dealers.csv")
    File.delete("test_cars.csv") if File.exist?("test_cars.csv")
  end

  it "calculates average price per make" do
    File.write("test_dealers.csv", "id,name\n1,Toyota Motors\n2,Honda Center\n")
    File.write("test_cars.csv", "id,make,model,price,dealer_id\n1,Toyota,Corolla,5000000,1\n2,Toyota,Yaris,3000000,1\n3,Honda,Civic,8000000,2\n")

    @importer.import_dealers_from_csv("test_dealers.csv")
    @importer.import_cars_from_csv("test_cars.csv")

    expect(@importer.average_price_per_make).to eq([
      ["Honda", 8_000_000.0],
      ["Toyota", 4_000_000.0]
    ])
  end

  it "finds dealers without cars" do
    File.write("test_dealers.csv", "id,name\n1,Toyota Motors\n2,Empty Dealership\n")
    File.write("test_cars.csv", "id,make,model,price,dealer_id\n1,Toyota,Corolla,5000000,1\n")

    @importer.import_dealers_from_csv("test_dealers.csv")
    @importer.import_cars_from_csv("test_cars.csv")

    expect(@importer.dealers_without_cars).to eq([
      ["Empty Dealership"]
    ])
  end

  it "skips bad dealer rows" do
    File.write("test_dealers.csv", "id,name\n1,Toyota Motors\nabc,Bad Dealer\n")

    @importer.import_dealers_from_csv("test_dealers.csv")

    expect(@importer.dealers_without_cars).to eq([
      ["Toyota Motors"]
    ])
  end

  it "skips bad car rows" do
    File.write("test_dealers.csv", "id,name\n1,Toyota Motors\n")
    File.write("test_cars.csv", "id,make,model,price,dealer_id\n1,Toyota,Corolla,5000000,1\n2,Toyota,Yaris,bad_price,1\n3,Honda,Civic,8000000,999\n")

    @importer.import_dealers_from_csv("test_dealers.csv")
    @importer.import_cars_from_csv("test_cars.csv")

    expect(@importer.average_price_per_make).to eq([
      ["Toyota", 5_000_000.0]
    ])
  end
end
