class WhatsAppGroup < ApplicationRecord
  has_many :expenses, dependent: :restrict_with_exception

  validates :name, :group_identifier, presence: true
  validates :group_identifier, uniqueness: true
end
