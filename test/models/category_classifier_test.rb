require "test_helper"

class CategoryClassifierTest < ActiveSupport::TestCase
  setup do
    %w[Alimentação Transporte Lazer Moradia Saúde Educação Assinaturas Outros].each do |name|
      Category.find_or_create_by!(name: name)
    end
  end

  test "classifies food expenses" do
    category = CategoryClassifier.call("almoco com cliente")

    assert_equal "Alimentação", category.name
  end

  test "falls back to outros" do
    category = CategoryClassifier.call("servico avulso")

    assert_equal "Outros", category.name
  end
end
