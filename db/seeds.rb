# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
user = User.find_or_create_by!(phone_number: "5511999999999") do |record|
  record.name = "Usuario Principal"
end

WhatsAppGroup.find_or_create_by!(group_identifier: "120363429217500914@g.us") do |record|
  record.name = "Controle Financeiro"
end

categories = [
  "Alimentação",
  "Transporte",
  "Lazer",
  "Moradia",
  "Saúde",
  "Educação",
  "Assinaturas",
  "Outros"
]

categories.each do |category_name|
  Category.find_or_create_by!(name: category_name)
end

[
  { name: "Alimentação", limit_amount: 1000 },
  { name: "Transporte", limit_amount: 400 },
  { name: "Lazer", limit_amount: 300 }
].each do |budget_data|
  category = Category.find_by!(name: budget_data[:name])
  Budget.find_or_create_by!(
    user: user,
    category: category,
    month: Date.current.month,
    year: Date.current.year
  ) do |budget|
    budget.limit_amount = budget_data[:limit_amount]
  end
end
