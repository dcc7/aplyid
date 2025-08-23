# frozen_string_literal: true

task default: [:run]

desc 'Calculate total cost of notifications'
task :run do
  require_relative 'services/notification_cost_calculator'
  require_relative 'services/notification_table_formatter'

  # instantiate calculator service and pass in data
  calculator = NotificationCostCalculator.new(
    prices_file: 'data/notification_prices.json',
    logs_file: 'data/notification_logs.json'
  )
  results = calculator.calculate

  # instantiate table presenter service and output
  puts NotificationTableFormatter.new(results)
end
