class WebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token

  def whatsapp
    payload = params.to_unsafe_h
    result = WhatsAppMessageProcessor.call(payload)
    EvolutionWebhookResponder.call(payload:, result:)
    render_result(result)
  end

  def messages_upsert
    payload = params.to_unsafe_h.merge(event: "messages.upsert")
    result = WhatsAppMessageProcessor.call(payload)
    EvolutionWebhookResponder.call(payload:, result:)
    render_result(result)
  end

  private

  def render_result(result)
    render json: {
      success: result.success?,
      ignored: result.ignored,
      reaction: result.reaction,
      message: result.message,
      expense_id: result.expense&.id
    }, status: :ok
  end
end
