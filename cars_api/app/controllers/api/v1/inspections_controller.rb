module Api
    module V1
        class InspectionsController < ApplicationController
            before_action :set_inspection, only: [:show, :update, :destroy]

            def index
                @inspections = Inspection.all
                render json: @inspections
            end

            def show
                render json: @inspection
            end

            def create
                @inspection = Inspection.new(inspection_params)
                if @inspection.save
                    render json: @inspection, status: :created
                else
                    render json: @inspection.errors, status: :unprocessable_entity
                end
            end

            def update
                if @inspection.update(inspection_params)
                    render json: @inspection
                else
                    render json: @inspection.errors, status: :unprocessable_entity
                end
            end

            def destroy
                @inspection.destroy
                head :no_content
            end

            private

            def set_inspection
                @inspection = Inspection.find(params[:id])
            rescue ActiveRecord::RecordNotFound
                render json: { error: "Inspection not found" }, status: :not_found
            end

            def inspection_params
                params.require(:inspection).permit(:car_id, :inspection_date, :status)
            end
        end
    end
end