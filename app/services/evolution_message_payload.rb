class EvolutionMessagePayload
  attr_reader :payload

  def self.call(payload)
    new(payload).call
  end

  def initialize(payload)
    @payload = payload.to_h.deep_symbolize_keys
  end

  def call
    {
      event: event_name,
      instance: payload[:instance].presence || payload[:instanceName].presence,
      remote_jid: remote_jid,
      sender_jid: sender_jid,
      message_id: message_id,
      from_me: from_me?,
      push_name: payload[:pushName].presence || payload.dig(:data, :pushName).presence,
      text: message_text,
      group_message: group_message?,
      raw: payload
    }
  end

  private

  def event_name
    normalize_event(payload[:event].presence || payload[:eventType].presence)
  end

  def message_node
    payload[:data].is_a?(Hash) ? payload[:data] : payload
  end

  def key_node
    message_node[:key] || {}
  end

  def remote_jid
    key_node[:remoteJid].presence || payload.dig(:data, :key, :remoteJid).presence
  end

  def sender_jid
    key_node[:participant].presence ||
      message_node[:participant].presence ||
      payload.dig(:sender, :id).presence ||
      remote_jid
  end

  def message_id
    key_node[:id].presence
  end

  def from_me?
    ActiveModel::Type::Boolean.new.cast(key_node[:fromMe])
  end

  def group_message?
    remote_jid.to_s.end_with?("@g.us")
  end

  def message_text
    msg = message_node[:message] || {}

    msg[:conversation].presence ||
      msg.dig(:extendedTextMessage, :text).presence ||
      msg.dig(:imageMessage, :caption).presence ||
      msg.dig(:videoMessage, :caption).presence ||
      payload[:message].presence
  end

  def normalize_event(value)
    return if value.blank?

    value.to_s.downcase.tr("_", ".").tr("-", ".")
  end
end
