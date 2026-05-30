class ExpenseMessageParser
  Result = Struct.new(:success?, :description, :value, :error, keyword_init: true)

  VALUE_PATTERN = /
    (?<amount>
      \d+(?:[.,]\d{1,2})?
    )
  \s*$
  /x

  def self.call(message)
    new(message).call
  end

  def initialize(message)
    @message = message.to_s.strip
  end

  def call
    return failure("Mensagem vazia.") if @message.blank?

    match = @message.match(VALUE_PATTERN)
    return failure("Nao consegui identificar o valor da despesa.") unless match

    description = @message.sub(VALUE_PATTERN, "").strip
    return failure("Nao consegui identificar a descricao da despesa.") if description.blank?

    value = normalize_value(match[:amount])
    return failure("Valor invalido.") unless value.positive?

    Result.new(success?: true, description: description, value: value)
  rescue ArgumentError
    failure("Valor invalido.")
  end

  private

  def failure(message)
    Result.new(success?: false, error: message)
  end

  def normalize_value(raw_value)
    BigDecimal(raw_value.tr(",", "."))
  end
end
