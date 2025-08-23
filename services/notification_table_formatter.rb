# frozen_string_literal: true

class NotificationTableFormatter
  def initialize(results, header: 'Company           Count    Cost', separator: '--------------------------------')
    @results = results
    @header = header
    @separator = separator
  end

  def to_s
    lines = [@header, @separator]
    @results.each { |summary| lines << format_row(summary) }
    lines.join("\n")
  end

  private

  def format_row(summary)
    format(
      '%<company>-18s%<count>-9d$%<cost>6.2f',
      company: summary['company'],
      count: summary['notification_count'],
      cost: summary['cost']
    )
  end
end
