class Expense < ApplicationRecord
  belongs_to :user
  belongs_to :category
  belongs_to :whats_app_group

  validates :description, :expense_date, presence: true
  validates :value, numericality: { greater_than: 0 }
  validates :external_message_id, uniqueness: { scope: :whats_app_group_id }, allow_blank: true

  scope :recent_first, -> { order(expense_date: :desc, created_at: :desc) }
  scope :for_month, ->(date) { where(expense_date: date.beginning_of_month..date.end_of_month) }
end
