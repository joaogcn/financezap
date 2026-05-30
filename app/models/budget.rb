class Budget < ApplicationRecord
  belongs_to :user
  belongs_to :category

  validates :month, inclusion: { in: 1..12 }
  validates :year, numericality: { greater_than_or_equal_to: 2000 }
  validates :limit_amount, numericality: { greater_than: 0 }
  validates :category_id, uniqueness: { scope: [ :user_id, :month, :year ] }

  scope :for_period, ->(date) { where(month: date.month, year: date.year) }

  def spent_amount
    user.expenses
      .where(category: category)
      .for_month(Date.new(year, month, 1))
      .sum(:value)
  end

  def usage_percentage
    return 0 if limit_amount.to_d.zero?

    ((spent_amount / limit_amount) * 100).round(1)
  end
end
