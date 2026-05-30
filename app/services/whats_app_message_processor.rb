class WhatsAppMessageProcessor
  Result = Struct.new(:success?, :reaction, :message, :expense, :ignored, keyword_init: true)

  def self.call(payload)
    new(payload).call
  end

  def initialize(payload)
    @payload = EvolutionMessagePayload.call(payload)
  end

  def call
    return ignored("Evento ignorado.") unless processable_event?
    return ignored("Mensagem fora de grupo.") unless @payload[:group_message]
    return ignored("Grupo nao monitorado.") unless monitored_group
    return failure("Payload sem texto.") if message_text.blank?
    return failure("Configure um usuario padrao antes de processar mensagens.") unless User.exists?
    return failure("Configure um grupo do WhatsApp antes de processar mensagens.") unless WhatsAppGroup.exists?

    existing_expense = find_existing_expense
    return success(reaction: "✅", expense: existing_expense, message: "Mensagem ja processada.") if existing_expense

    return process_summary if normalized_text == "resumo"
    return process_budgets if normalized_text == "limites"

    process_expense
  end

  private

  def process_expense
    parsed = ExpenseMessageParser.call(message_text)
    return failure(parsed.error) unless parsed.success?

    user = resolve_user
    group = resolve_group
    category = CategoryClassifier.call(parsed.description)

    expense = Expense.create(
      user: user,
      category: category,
      whats_app_group: group,
      description: parsed.description,
      value: parsed.value,
      expense_date: Date.current,
      raw_message: message_text,
      external_message_id: @payload[:message_id],
      message_remote_jid: @payload[:remote_jid],
      message_sender_jid: @payload[:sender_jid]
    )

    return success(reaction: "✅", expense: expense) if expense.persisted?

    failure(expense.errors.full_messages.to_sentence)
  end

  def process_summary
    summary = MonthlySummary.new(user: resolve_user)
    lines = summary.expenses_by_category.map do |category_name, total|
      "#{category_name}: #{ApplicationController.helpers.number_to_currency(total, unit: 'R$ ', separator: ',', delimiter: '.')}"
    end

    message = [
      "Resumo de #{I18n.l(Date.current, format: '%B/%Y').capitalize}",
      *lines,
      "",
      "Total: #{ApplicationController.helpers.number_to_currency(summary.total_spent, unit: 'R$ ', separator: ',', delimiter: '.')}"
    ].join("\n")

    success(reaction: "✅", message: message)
  end

  def process_budgets
    budgets = resolve_user.budgets.for_period(Date.current).includes(:category)
    return success(reaction: "✅", message: "Nenhum limite configurado para este mes.") if budgets.empty?

    lines = budgets.sort_by { |budget| budget.category.name }.map do |budget|
      spent = ApplicationController.helpers.number_to_currency(budget.spent_amount, unit: "R$ ", separator: ",", delimiter: ".")
      limit = ApplicationController.helpers.number_to_currency(budget.limit_amount, unit: "R$ ", separator: ",", delimiter: ".")
      "#{budget.category.name}: #{spent} / #{limit}"
    end

    success(reaction: "✅", message: lines.join("\n"))
  end

  def success(reaction:, expense: nil, message: nil)
    Result.new(success?: true, reaction: reaction, expense: expense, message: message, ignored: false)
  end

  def failure(message)
    Result.new(success?: false, reaction: "❌", message: message, ignored: false)
  end

  def ignored(message)
    Result.new(success?: true, reaction: nil, message: message, ignored: true)
  end

  def resolve_user
    sender_phone = normalized_phone(@payload[:sender_jid])
    User.find_by(phone_number: sender_phone) || User.first
  end

  def resolve_group
    monitored_group
  end

  def message_text
    @payload[:text].presence
  end

  def normalized_text
    I18n.transliterate(message_text.to_s.downcase.strip)
  end

  def monitored_group
    @monitored_group ||= WhatsAppGroup.find_by(group_identifier: @payload[:remote_jid])
  end

  def find_existing_expense
    return if @payload[:message_id].blank? || monitored_group.blank?

    Expense.find_by(
      whats_app_group: monitored_group,
      external_message_id: @payload[:message_id]
    )
  end

  def normalized_phone(jid)
    jid.to_s.split("@").first.presence
  end

  def processable_event?
    event = @payload[:event].to_s
    return true if event.blank?

    event.casecmp("messages.upsert").zero? ||
      event.casecmp("messages_upsert").zero? ||
      event.casecmp("messages-upsert").zero?
  end
end
