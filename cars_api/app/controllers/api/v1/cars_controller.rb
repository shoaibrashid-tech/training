module Api
    module V1
        class CarsController < ApplicationController
            before_action :set_car, only: [:show, :update, :destroy]

            def index
                page = [params.fetch(:page, 1).to_i, 1].max
                per_page = params.fetch(:limit, 10).to_i.clamp(1..100)
                offset = (page - 1) * per_page
                total_count = Car.count
                total_pages = (total_count / per_page.to_f).ceil
                cars = Car.includes(:dealer, :inspections).limit(per_page).offset(offset)
                render json: {
                    cars: ActiveModelSerializers::SerializableResource.new(cars),
                    meta: {
                        total_count: total_count,
                        total_pages: total_pages,
                        current_page: page,
                        per_page: per_page
                    }
                }
            end

            def show
                render json: @car
            end

            def create
                @car = Car.new(car_params)
                if @car.save
                    render json: @car, status: :created
                else
                    render json: @car.errors, status: :unprocessable_entity
                end
            end

            def update
                if @car.update(car_params_update)
                    render json: @car
                else
                    render json: @car.errors, status: :unprocessable_entity
                end
            end

            def destroy
                @car.destroy
                head :no_content
            end

            private

            def set_car
                @car = Car.find(params[:id])
            rescue ActiveRecord::RecordNotFound
                render json: { error: "Car not found" }, status: :not_found
            end

            def car_params
                params.require(:car).permit(:make, :model, :price, :dealer_id)
            end

            def car_params_update
                params.require(:car).permit(:make, :model, :price)
            end
        end
    end
end