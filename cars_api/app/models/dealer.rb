class Dealer < ApplicationRecord
    has_many :cars, dependent: :destroy

    validates :name, presence: true
end
