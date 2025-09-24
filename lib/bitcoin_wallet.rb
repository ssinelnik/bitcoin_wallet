require 'bitcoin'
require 'securerandom'
require 'json'
require_relative 'mempool_client'
require_relative 'transaction_builder'

class BitcoinWallet
  PRIVATE_KEY_FILE = 'storage/private_key.dat'
  SIGNET_NETWORK = :signet

  def initialize
    Bitcoin.chain_params = SIGNET_NETWORK
    @mempool_client = MempoolClient.new
    @tx_builder = TransactionBuilder.new
    load_or_generate_key
  end

  def get_balance
    balance = @mempool_client.get_address_balance(@address)
    puts "Баланс адреса #{@address}: #{balance} BTC"
    balance
  end

  def send_transaction(amount, to_address)
    # Проверка баланса
    current_balance = @mempool_client.get_address_balance(@address)
    fee = 0.00001 # Базовая комиссия
    total_needed = amount + fee

    if current_balance < total_needed
      puts "Недостаточно средств. Баланс: #{current_balance} BTC, требуется: #{total_needed} BTC"
      return false
    end

    # Получение UTXO
    utxos = @mempool_client.get_utxos(@address)

    # Создание и подпись транзакции
    tx = @tx_builder.create_transaction(
      utxos: utxos,
      to_address: to_address,
      amount: amount,
      change_address: @address,
      private_key: @private_key,
      fee: fee
    )

    # Отправка транзакции
    if tx
      txid = @mempool_client.broadcast_transaction(tx)
      puts "Транзакция отправлена. TXID: #{txid}"
      true
    else
      puts "Ошибка при создании транзакции"
      false
    end
  end

  private

  def load_or_generate_key
    if File.exist?(PRIVATE_KEY_FILE)
      load_private_key
    else
      generate_and_save_key
    end
    generate_address
  end

  def generate_and_save_key
    @private_key = Bitcoin::Key.generate
    save_private_key(@private_key.priv)
    puts "Новый приватный ключ сгенерирован и сохранен"
  end

  def save_private_key(priv_key)
    Dir.mkdir('storage') unless Dir.exist?('storage')
    File.write(PRIVATE_KEY_FILE, priv_key)
  end

  def load_private_key
    priv_key_hex = File.read(PRIVATE_KEY_FILE).strip
    @private_key = Bitcoin::Key.new(priv: priv_key_hex)
    puts "Приватный ключ загружен из файла"
  end

  def generate_address
    @address = @private_key.addr
    puts "Bitcoin адрес: #{@address}"
  end
end
