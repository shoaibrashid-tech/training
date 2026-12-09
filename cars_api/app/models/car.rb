class Car < ApplicationRecord
    belongs_to :dealer
    has_many :inspections, dependent: :destroy

    enum :status, { available: 0, sold: 1 }, default: :available, validate: true

    validates :make, :model, :price, :status, presence: true
    validates :price, numericality: { greater_than_or_equal_to: 0 }

    scope :available, -> { where(status: :available) }
    scope :cheaper_than, ->(price) { where("price < ?", price) }
    scope :filtered_by_make, ->(make) { where(make: make) }
end
