class Category < ApplicationRecord
  has_many :expenses, dependent: :restrict_with_exception
  has_many :budgets, dependent: :restrict_with_exception

  validates :name, presence: true, uniqueness: true

  scope :ordered, -> { order(:name) }
end
