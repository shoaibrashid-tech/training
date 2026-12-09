module Api
    module V1
        class DealersController < ApplicationController
            before_action :set_dealer, only: [:show, :update, :destroy, :cars]

            def index
                @dealers = Dealer.all
                render json: @dealers
            end

            def show
                render json: @dealer
            end

            def create
                @dealer = Dealer.new(dealer_params)
                if @dealer.save
                    render json: @dealer, status: :created
                else
                    render json: @dealer.errors, status: :unprocessable_entity
                end
            end

            def update
                if @dealer.update(dealer_params)
                    render json: @dealer
                else
                    render json: @dealer.errors, status: :unprocessable_entity
                end
            end

            def destroy
                @dealer.destroy
                head :no_content
            end

            def cars
                @cars = get_filtered_cars
                render json: @cars
            end

            private

            def set_dealer
                @dealer = Dealer.find(params[:id])
            rescue ActiveRecord::RecordNotFound
                render json: { error: "Dealer not found" }, status: :not_found
            end

            def dealer_params
                params.require(:dealer).permit(:name)
            end

            def get_filtered_cars
                cars = @dealer.cars
                cars = cars.filtered_by_make(params[:make]) if params[:make].present?
                cars = cars.cheaper_than(params[:max_price]) if params[:max_price].present?
                cars
            end
        end
    end
end