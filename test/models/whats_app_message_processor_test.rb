require "test_helper"

class WhatsAppMessageProcessorTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(name: "Usuario Principal", phone_number: "5511999999999")
    @group = WhatsAppGroup.create!(name: "Controle Financeiro", group_identifier: "120363000000000000@g.us")

    %w[Alimentação Transporte Lazer Moradia Saúde Educação Assinaturas Outros].each do |name|
      Category.find_or_create_by!(name: name)
    end
  end

  test "creates an expense from a valid message" do
    result = WhatsAppMessageProcessor.call(
      event: "messages.upsert",
      data: {
        key: {
          remoteJid: @group.group_identifier,
          fromMe: false,
          id: "MSG-1",
          participant: "#{@user.phone_number}@s.whatsapp.net"
        },
        message: {
          conversation: "uber 22"
        }
      }
    )

    assert result.success?
    assert_equal "✅", result.reaction
    assert_equal 1, Expense.count
    assert_equal "Transporte", Expense.last.category.name
  end

  test "creates an expense from a group message marked as from me" do
    result = WhatsAppMessageProcessor.call(
      event: "messages.upsert",
      data: {
        key: {
          remoteJid: @group.group_identifier,
          fromMe: true,
          id: "MSG-FROM-ME",
          participant: "111823919554668@lid"
        },
        message: {
          conversation: "uber 60"
        }
      }
    )

    assert result.success?
    assert_not result.ignored
    assert_equal "✅", result.reaction
    assert_equal 1, Expense.count
  end

  test "returns error reaction for invalid message" do
    result = WhatsAppMessageProcessor.call(
      event: "messages.upsert",
      data: {
        key: {
          remoteJid: @group.group_identifier,
          fromMe: false,
          id: "MSG-2",
          participant: "#{@user.phone_number}@s.whatsapp.net"
        },
        message: {
          conversation: "sem valor"
        }
      }
    )

    assert_not result.success?
    assert_equal "❌", result.reaction
  end

  test "ignores message from unmonitored group" do
    result = WhatsAppMessageProcessor.call(
      event: "messages.upsert",
      data: {
        key: {
          remoteJid: "120363999999999999@g.us",
          fromMe: false,
          id: "MSG-3",
          participant: "#{@user.phone_number}@s.whatsapp.net"
        },
        message: {
          conversation: "uber 22"
        }
      }
    )

    assert result.success?
    assert result.ignored
    assert_nil result.reaction
  end
end
