#!/usr/bin/env ruby

require_relative 'lib/bitcoin_wallet'

def main
  wallet = BitcoinWallet.new

  if ARGV.empty?
    puts "Использование:"
    puts "  ruby wallet.rb balance              - показать баланс"
    puts "  ruby wallet.rb send <amount> <address> - отправить средства"
    return
  end

  command = ARGV

  case command
  when 'balance'
    wallet.get_balance
  when 'send'
    if ARGV.length < 3
      puts "Использование: ruby wallet.rb send <amount> <address>"
      return
    end

    amount = ARGV.to_f
    address = ARGV

    wallet.send_transaction(amount, address)
  else
    puts "Неизвестная команда: #{command}"
  end
end

main if __FILE__ == $0
