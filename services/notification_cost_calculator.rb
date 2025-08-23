# frozen_string_literal: true

require 'json'
require 'bigdecimal'
require 'bigdecimal/util'

class NotificationCostCalculator
  def initialize(prices_file:, logs_file:)
    @prices_file = prices_file
    @logs_file   = logs_file
  end

  def calculate
    prices = parse_prices
    logs   = parse_logs

    results = {}

    logs.each do |log|
      company = log['company']
      country = log['country']
      type    = log['type']&.downcase

      next if company.nil? || country.nil? || type.nil?
      next unless prices[type] && prices[type][country]

      cost = BigDecimal(prices[type][country])

      results[company] ||= { 'company' => company, 'notification_count' => 0, 'cost' => 0 }
      results[company]['notification_count'] += 1
      results[company]['cost'] += cost
    end

    results.values.map do |entry|
      entry.merge('cost' => entry['cost'].to_f.round(2))
    end
  end

  private

  def parse_prices
    prices_array = JSON.parse(File.read(@prices_file))
    prices = {}
    prices_array.each do |entry|
      type_key = entry['notification_type'].downcase
      prices[type_key] = entry['prices'].transform_values { |v| BigDecimal(v.to_s) }
    end
    prices
  end

  def parse_logs
    JSON.parse(File.read(@logs_file))
  end
end
