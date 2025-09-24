require 'net/http'
require 'json'

class MempoolClient
  BASE_URL = 'https://mempool.space/signet/api'

  def get_address_balance(address)
    response = make_request("/address/#{address}")
    return 0 unless response

    # Конвертируем сатоши в BTC
    (response['chain_stats']['funded_txo_sum'] - response['chain_stats']['spent_txo_sum']) / 100_000_000.0
  end

  def get_utxos(address)
    response = make_request("/address/#{address}/utxo")
    return [] unless response

    response.map do |utxo|
      {
        txid: utxo['txid'],
        vout: utxo['vout'],
        value: utxo['value']
      }
    end
  end

  def broadcast_transaction(raw_tx)
    uri = URI("#{BASE_URL}/tx")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true

    request = Net::HTTP::Post.new(uri.path)
    request.body = raw_tx
    request.content_type = 'text/plain'

    response = http.request(request)

    if response.code == '200'
      response.body.strip
    else
      puts "Ошибка отправки транзакции: #{response.body}"
      nil
    end
  end

  private

  def make_request(endpoint)
    uri = URI("#{BASE_URL}#{endpoint}")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true

    request = Net::HTTP::Get.new(uri.path)
    response = http.request(request)

    if response.code == '200'
      JSON.parse(response.body)
    else
      puts "Ошибка API запроса: #{response.code} #{response.body}"
      nil
    end
  rescue StandardError => e
    puts "Ошибка соединения: #{e.message}"
    nil
  end
end
