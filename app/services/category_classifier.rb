class CategoryClassifier
  KEYWORDS = {
    "Alimentação" => %w[almoco almoço janta jantar lanche mercado ifood restaurante padaria cafe café hamburguer hambúrguer],
    "Transporte" => %w[uber onibus ônibus gasolina 99 taxi táxi estacionamento pedagio pedágio],
    "Lazer" => %w[cinema bar show viagem passeio jogo],
    "Moradia" => %w[aluguel condominio condomínio luz agua água internet reforma],
    "Saúde" => %w[medico médico farmacia farmácia exame consulta plano],
    "Educação" => %w[curso faculdade escola livro]
  }.freeze

  def self.call(description)
    new(description).call
  end

  def initialize(description)
    @description = I18n.transliterate(description.to_s.downcase)
  end

  def call
    category_name = KEYWORDS.find do |_name, words|
      words.any? { |word| @description.include?(I18n.transliterate(word)) }
    end&.first || "Outros"

    Category.find_by(name: category_name) || Category.find_by(name: "Outros")
  end
end
