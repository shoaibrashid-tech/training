class CarSerializer < ActiveModel::Serializer
  attributes :id, :make, :model, :price, :formatted_price
  belongs_to :dealer
  has_many :inspections

  def formatted_price
    "$#{'%.2f' % object.price}"
  end
end