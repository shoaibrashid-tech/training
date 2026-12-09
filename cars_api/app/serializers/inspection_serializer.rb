class InspectionSerializer < ActiveModel::Serializer
  attributes :id, :inspection_date, :status
  belongs_to :car
end
