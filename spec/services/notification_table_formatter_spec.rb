# frozen_string_literal: true

require_relative '../../services/notification_table_formatter'

RSpec.describe NotificationTableFormatter do
  describe '#to_s' do
    let(:results) do
      [
        { 'company' => 'Apple',  'notification_count' => 2, 'cost' => 0.15 },
        { 'company' => 'Google', 'notification_count' => 1, 'cost' => 0.10 }
      ]
    end

    subject(:formatter) { described_class.new(results) }

    it 'returns a formatted table string' do
      table_string = formatter.to_s

      # Check the headers
      expect(table_string).to include('Company           Count    Cost')
      expect(table_string).to include('--------------------------------')

      # Check each company row
      expect(table_string).to include('Apple             2        $  0.15')
      expect(table_string).to include('Google            1        $  0.10')
    end

    it 'returns a string' do
      expect(formatter.to_s).to be_a(String)
    end

    context 'with empty results' do
      let(:results) { [] }
    
      it 'returns table with only headers and separator' do
        expect(formatter.to_s).to eq("Company           Count    Cost\n--------------------------------")
      end
    end
  end
end
