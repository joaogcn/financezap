require "test_helper"

class ExpenseMessageParserTest < ActiveSupport::TestCase
  test "parses description and integer value" do
    result = ExpenseMessageParser.call("almoco 35")

    assert result.success?
    assert_equal "almoco", result.description
    assert_equal BigDecimal("35"), result.value
  end

  test "parses decimal value with comma" do
    result = ExpenseMessageParser.call("mercado 42,90")

    assert result.success?
    assert_equal "mercado", result.description
    assert_equal BigDecimal("42.90"), result.value
  end

  test "returns error when value is missing" do
    result = ExpenseMessageParser.call("gastei alguma coisa")

    assert_not result.success?
    assert_equal "Nao consegui identificar o valor da despesa.", result.error
  end
end
