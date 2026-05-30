require "net/http"
require "json"

class EvolutionApiClient
  def initialize(
    base_url: ENV.fetch("EVOLUTION_API_URL", "http://host.docker.internal:8080"),
    api_key: ENV.fetch("EVOLUTION_API_KEY", "1234567890")
  )
    @base_url = base_url
    @api_key = api_key
  end

  def send_reaction(instance:, remote_jid:, message_id:, from_me:, reaction:)
    post(
      "/message/sendReaction/#{instance}",
      {
        key: {
          remoteJid: remote_jid,
          fromMe: from_me,
          id: message_id
        },
        reaction: reaction
      }
    )
  end

  def send_text(instance:, remote_jid:, text:, quoted_message_id: nil, quoted_text: nil)
    body = {
      number: remote_jid,
      text: text
    }

    if quoted_message_id.present?
      body[:quoted] = {
        key: {
          id: quoted_message_id
        },
        message: {
          conversation: quoted_text.to_s
        }
      }
    end

    post("/message/sendText/#{instance}", body)
  end

  private

  def post(path, body)
    uri = URI.join(ensure_trailing_slash(@base_url), path.delete_prefix("/"))
    request = Net::HTTP::Post.new(uri)
    request["Content-Type"] = "application/json"
    request["apikey"] = @api_key
    request.body = JSON.generate(body)

    Net::HTTP.start(
      uri.hostname,
      uri.port,
      use_ssl: uri.scheme == "https"
    ) do |http|
      http.request(request)
    end
  end

  def ensure_trailing_slash(value)
    value.end_with?("/") ? value : "#{value}/"
  end
end
