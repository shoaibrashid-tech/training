require "rails_helper"

RSpec.describe "Api::V1::Cars", type: :request do
  let!(:dealer) { Dealer.create!(name: "Test Dealer") }
  let!(:car) { Car.create!(make: "Toyota", model: "Corolla", price: 20_000, dealer: dealer) }

  describe "GET /api/v1/cars" do
    it "returns a paginated list of serialized cars" do
      get "/api/v1/cars", params: { page: 1, per_page: 10 }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["cars"].length).to eq(1)
      expect(json["cars"].first["make"]).to eq("Toyota")
      expect(json["cars"].first).not_to have_key("created_at")
      expect(json["meta"]["total_count"]).to eq(1)
    end
  end

  describe "GET /api/v1/cars/:id" do
    it "returns the serialized car with dealer and inspections" do
      get "/api/v1/cars/#{car.id}"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["make"]).to eq("Toyota")
      expect(json["dealer"]["name"]).to eq("Test Dealer")
      expect(json).not_to have_key("created_at")
    end

    it "returns 404 when the car does not exist" do
      get "/api/v1/cars/999999"

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/v1/cars" do
    it "creates a new car" do
      expect {
        post "/api/v1/cars",
             params: { car: { make: "Honda", model: "Civic", price: 22_000, dealer_id: dealer.id } },
             as: :json
      }.to change(Car, :count).by(1)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)

      expect(json["make"]).to eq("Honda")
      expect(json["dealer"]["name"]).to eq("Test Dealer")
    end

    it "returns unprocessable entity status with invalid params" do
      expect {
        post "/api/v1/cars",
             params: { car: { make: "", model: "", price: -100, dealer_id: nil } },
             as: :json
      }.not_to change(Car, :count)

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)

      expect(json).to have_key("make")
      expect(json).to have_key("model")
      expect(json).to have_key("price")
      expect(json).to have_key("dealer")
    end
  end

  describe "PUT /api/v1/cars/:id" do
    it "updates an existing car" do
      put "/api/v1/cars/#{car.id}", params: { car: { price: 21_000 } }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["price"].to_f).to eq(21_000.0)
    end
  end

  describe "DELETE /api/v1/cars/:id" do
    it "deletes an existing car" do
      expect {
        delete "/api/v1/cars/#{car.id}"
      }.to change(Car, :count).by(-1)

      expect(response).to have_http_status(:no_content)
      expect(Car.find_by(id: car.id)).to be_nil
    end
  end

  describe "GET /api/v1/cars with filters" do
    let!(:car2) { Car.create!(make: "Honda", model: "Civic", price: 22_000, dealer: dealer) }
    let!(:car3) { Car.create!(make: "Toyota", model: "Camry", price: 25_000, dealer: dealer) }

    it "filters cars by make" do
      get "/api/v1/cars", params: { make: "Toyota" }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["cars"].length).to eq(2)
      expect(json["cars"].all? { |c| c["make"] == "Toyota" }).to be true
    end

    it "filters cars by max_price" do
      get "/api/v1/cars", params: { max_price: 22_000 }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      # Note: expects 1 if cheaper_than uses `<`, or 2 if cheaper_than uses `<=`
      expect(json["cars"].length).to eq(2)
      expect(json["cars"].all? { |c| c["price"].to_f <= 22_000 }).to be true
    end

    it "filters cars by make and max_price" do
      get "/api/v1/cars", params: { make: "Toyota", max_price: 22_000 }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["cars"].length).to eq(1)
      expect(json["cars"].first["make"]).to eq("Toyota")
      expect(json["cars"].first["price"].to_f).to be <= 22_000
    end
  end
end
