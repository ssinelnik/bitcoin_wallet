
require 'bitcoin'

class TransactionBuilder
  def create_transaction(utxos:, to_address:, amount:, change_address:, private_key:, fee:)
    # Выбор UTXO для покрытия суммы + комиссии
    selected_utxos, total_input = select_utxos(utxos, amount + fee)

    unless selected_utxos
      puts "Недостаточно UTXO для транзакции"
      return nil
    end

    # Создание транзакции
    tx = Bitcoin::Tx.new

    # Добавление входов
    selected_utxos.each do |utxo|
      outpoint = Bitcoin::OutPoint.new(utxo[:txid], utxo[:vout])
      tx_in = Bitcoin::TxIn.new(out_point: outpoint)
      tx.in << tx_in
    end

    # Добавление выходов
    # 1. Выход получателю
    amount_satoshi = (amount * 100_000_000).to_i
    script_pubkey = Bitcoin::Script.to_p2pkh(Bitcoin.hash160(to_address))
    tx_out = Bitcoin::TxOut.new(value: amount_satoshi, script_pubkey: script_pubkey)
    tx.out << tx_out

    # 2. Сдача (если есть)
    change_amount = total_input - amount_satoshi - (fee * 100_000_000).to_i
    if change_amount > 0
      change_script = Bitcoin::Script.to_p2pkh(Bitcoin.hash160(change_address))
      change_out = Bitcoin::TxOut.new(value: change_amount, script_pubkey: change_script)
      tx.out << change_out
    end

    # Подпись входов
    selected_utxos.each_with_index do |utxo, index|
      sig_hash = tx.signature_hash_for_input(index, utxo[:script_pubkey])
      signature = private_key.sign(sig_hash)
      script_sig = Bitcoin::Script.new << signature << private_key.pub
      tx.in[index].script_sig = script_sig
    end

    tx.to_hex
  end

  private

  def select_utxos(utxos, needed_amount_btc)
    needed_satoshi = (needed_amount_btc * 100_000_000).to_i
    selected = []
    total = 0

    # Простой алгоритм: берем UTXO пока не накопим нужную сумму
    utxos.each do |utxo|
      selected << utxo
      total += utxo[:value]

      break if total >= needed_satoshi
    end

    if total >= needed_satoshi
      [selected, total]
    else
      [nil, 0]
    end
  end
end
