#!/usr/bin/env ruby

# Script para testar os parsers com emails de exemplo

require_relative 'config/environment'

# Lista de arquivos de teste
email_files = [
  'emails/email1.eml', # Fornecedor A
  'emails/email2.eml', # Fornecedor A
  'emails/email3.eml', # Fornecedor A (sem contato)
  'emails/email4.eml', # Parceiro B
  'emails/email5.eml', # Parceiro B
  'emails/email6.eml'  # Parceiro B (sem contato)
]

puts "🧪 Testando parsers com emails de exemplo...\n\n"

email_files.each do |file_path|
  puts "📧 Testando: #{file_path}"
  puts "=" * 50

  begin
    # Processa o email
    result = EmailProcessor.process(file_path)

    # Mostra resultado
    puts "✅ Sucesso: #{result[:success]}"
    puts "📧 Sender: #{result[:sender]}"
    puts "🔧 Parser: #{result[:parser_class]}"

    if result[:success]
      data = result[:extracted_data]
      puts "👤 Nome: #{data[:name]}"
      puts "📧 Email: #{data[:email]}"
      puts "📞 Telefone: #{data[:phone]}"
      puts "🛍️ Produto: #{data[:product_code]}"
      puts "📝 Assunto: #{data[:subject]}"
    else
      puts "❌ Erro: #{result[:error]}"
    end

  rescue => e
    puts "💥 Erro ao processar: #{e.message}"
  end

  puts "\n" + "=" * 50 + "\n\n"
end

puts "🏁 Teste concluído!"
