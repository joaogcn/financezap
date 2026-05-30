require "test_helper"

class EvolutionWebhookResponderTest < ActiveSupport::TestCase
  class FakeClient
    attr_reader :calls

    def initialize
      @calls = []
    end

    def send_text(**payload)
      @calls << payload
    end
  end

  test "sends text back to evolution for processable message" do
    client = FakeClient.new
    result = Struct.new(:ignored, :reaction, :message, :success?, :expense).new(false, "✅", nil, false, nil)

    EvolutionWebhookResponder.call(
      payload: {
        event: "messages.upsert",
        instance: "financezap",
        data: {
          key: {
            remoteJid: "120363429217500914@g.us",
            fromMe: true,
            id: "MSG-REACTION-1"
          }
        }
      },
      result:,
      client:
    )

    assert_equal 1, client.calls.size
    assert_equal(
      {
        instance: "financezap",
        remote_jid: "120363429217500914@g.us",
        text: "Nao consegui processar essa mensagem.",
        quoted_message_id: "MSG-REACTION-1",
        quoted_text: nil
      },
      client.calls.first
    )
  end

  test "does not send text for ignored result" do
    client = FakeClient.new
    result = Struct.new(:ignored, :reaction, :message, :success?, :expense).new(true, nil, nil, true, nil)

    EvolutionWebhookResponder.call(
      payload: {
        event: "messages.upsert",
        instance: "financezap",
        data: {
          key: {
            remoteJid: "120363429217500914@g.us",
            fromMe: true,
            id: "MSG-REACTION-2"
          }
        }
      },
      result:,
      client:
    )

    assert_empty client.calls
  end
end
