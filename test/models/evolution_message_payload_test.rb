require "test_helper"

class EvolutionMessagePayloadTest < ActiveSupport::TestCase
  test "normalizes messages upsert payload for group text" do
    normalized = EvolutionMessagePayload.call(
      event: "messages.upsert",
      instance: "financezap",
      data: {
        key: {
          remoteJid: "120363000000000000@g.us",
          fromMe: false,
          id: "ABC123",
          participant: "5511999999999@s.whatsapp.net"
        },
        pushName: "Carlos",
        message: {
          conversation: "almoco 35"
        }
      }
    )

    assert_equal "messages.upsert", normalized[:event]
    assert_equal "120363000000000000@g.us", normalized[:remote_jid]
    assert_equal "5511999999999@s.whatsapp.net", normalized[:sender_jid]
    assert_equal "almoco 35", normalized[:text]
    assert normalized[:group_message]
  end
end
