class User < ApplicationRecord
  has_many :expenses, dependent: :destroy
  has_many :budgets, dependent: :destroy

  validates :name, :phone_number, presence: true
  validates :phone_number, uniqueness: true
end
