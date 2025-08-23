require_relative '../../services/notification_cost_calculator'

RSpec.describe NotificationCostCalculator do
    let(:prices_file) { 'spec/fixtures/prices.json' }
    let(:logs_file) { 'spec/fixtures/logs.json' }

    subject(:calculator) { described_class.new(prices_file:, logs_file:) }

    describe '#calculate' do
        context 'with valid prices and logs' do
            before do
                File.write(prices_file, [
                    { "notification_type" => "sms", "prices" => { "AU" => 0.10, "NZ" => 0.15 } },
                    { "notification_type" => "email", "prices" => { "AU" => 0.05 } }
                ].to_json)

                File.write(logs_file, [
                    { "company" => "Apple", "country" => "AU", "type" => "sms" },
                    { "company" => "Apple", "country" => "AU", "type" => "email" },
                    { "company" => "Google", "country" => "NZ", "type" => "sms" }
                  ].to_json)
            end

            it 'calculates correct totals per company' do
                result = calculator.calculate

                expect(result).to include(
                    a_hash_including("company" => "Apple", "notification_count" => 2, "cost" => 0.15),
                    a_hash_including("company" => "Google", "notification_count" => 1, "cost" => 0.15)
                )
            end
        end

        context 'when logs contain nil values' do
            before do
                File.write(prices_file, [{ "notification_type" => "sms", "prices" => { "AU" => 0.10 } }].to_json)
                File.write(logs_file, [{ "company" => nil, "country" => "AU", "type" => "sms" }].to_json)
            end

            it 'skips invalid logs' do
                expect(calculator.calculate).to eq([])
              end
            end
        end

        context 'when prices are missing for a country' do
            before do
              File.write(prices_file, [{ "notification_type" => "sms", "prices" => { "AU" => 0.10 } }].to_json)
              File.write(logs_file, [{ "company" => "Apple", "country" => "NZ", "type" => "sms" }].to_json)
            end
      
            it 'ignores unmatched logs' do
              expect(calculator.calculate).to eq([])
            end
          end

        context 'with zero prices' do
            before do
                File.write(prices_file, [
                { "notification_type" => "sms", "prices" => { "AU" => 0.0 } },
                { "notification_type" => "email", "prices" => { "AU" => 0.0 } }
                ].to_json)
        
                File.write(logs_file, [
                { "company" => "Apple", "country" => "AU", "type" => "sms" },
                { "company" => "Apple", "country" => "AU", "type" => "email" }
                ].to_json)
            end
        
            it 'sums to zero correctly' do
                result = calculator.calculate
                expect(result).to include(
                a_hash_including("company" => "Apple", "notification_count" => 2, "cost" => 0.0)
                )
            end
        end

        context 'with rounding edge cases' do
            before do
              File.write(prices_file, [
                { "notification_type" => "sms", "prices" => { "AU" => 0.333 } }
              ].to_json)
      
              File.write(logs_file, [
                { "company" => "Apple", "country" => "AU", "type" => "sms" },
                { "company" => "Apple", "country" => "AU", "type" => "sms" }
              ].to_json)
            end
      
            it 'rounds totals to 2 decimal places' do
              result = calculator.calculate
              expect(result).to include(
                a_hash_including("company" => "Apple", "notification_count" => 2, "cost" => 0.67)
              )
            end
          end

    end

        
      

