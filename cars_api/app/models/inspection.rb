class Inspection < ApplicationRecord
    belongs_to :car
    enum :status, { pending: 0, passed: 1, failed: 2 }, default: :pending, validate: true
    validates :inspection_date, presence: true, if: -> { status.in?(["passed", "failed"]) }
    validates :status, presence: true

    validate :inspection_cannot_be_in_the_future

    private
    def inspection_cannot_be_in_the_future
        if inspection_date.present? && inspection_date > Date.today
            errors.add(:inspection_date, "cannot be in the future")
        end
    end
end
