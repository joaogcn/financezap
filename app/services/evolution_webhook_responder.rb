class EvolutionWebhookResponder
  def self.call(payload:, result:, client: EvolutionApiClient.new)
    new(payload:, result:, client:).call
  end

  def initialize(payload:, result:, client:)
    @payload = EvolutionMessagePayload.call(payload)
    @result = result
    @client = client
  end

  def call
    return if @result.ignored
    return if @payload[:instance].blank?
    return if @payload[:remote_jid].blank?
    return if response_text.blank?

    @client.send_text(
      instance: @payload[:instance],
      remote_jid: @payload[:remote_jid],
      text: response_text,
      quoted_message_id: @payload[:message_id],
      quoted_text: @payload[:text]
    )
  rescue StandardError => error
    Rails.logger.error("EVOLUTION_WEBHOOK_RESPONDER error=#{error.class}: #{error.message}")
  end

  private

  def response_text
    return @response_text if defined?(@response_text)

    @response_text =
      if @result.message.present?
        @result.message
      elsif @result.success? && @result.expense.present?
        success_message_for(@result.expense)
      else
        "Nao consegui processar essa mensagem."
      end
  end

  def success_message_for(expense)
    value = helpers.number_to_currency(expense.value, unit: "R$ ", separator: ",", delimiter: ".")
    budget = Budget.find_by(
      user: expense.user,
      category: expense.category,
      month: expense.expense_date.month,
      year: expense.expense_date.year
    )

    budget_text =
      if budget.present?
        remaining = budget.limit_amount - budget.spent_amount
        remaining_label = helpers.number_to_currency(remaining, unit: "R$ ", separator: ",", delimiter: ".")
        "Budget restante: #{remaining_label}"
      else
        "Budget restante: sem limite configurado"
      end

    "Gasto adicionado: #{expense.description} (#{value})\n#{budget_text}"
  end

  def helpers
    ApplicationController.helpers
  end
end
