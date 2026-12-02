# Daily counts of UsageEvent names, one row per day with zeros filled in,
# printed as CSV by `bin/rails usage:report` for the usage curves in the Demo Day deck.
class UsageReport
  attr_reader :from, :to

  def initialize(from: nil, to: Date.current)
    @to = to
    @from = from || first_day || to
  end

  def rows
    (from..to).map { |day| [day, *UsageEvent::NAMES.map { |name| counts.fetch([name, day.to_s], 0) }] }
  end

  def to_csv
    [["date", *UsageEvent::NAMES], *rows].map { |row| row.join(",") }.join("\n") + "\n"
  end

  private

  def first_day
    UsageEvent.minimum(:created_at)&.to_date
  end

  def counts
    @counts ||= UsageEvent.where(created_at: from.beginning_of_day..to.end_of_day)
                          .group(:name, Arel.sql("DATE(created_at)")).count
                          .transform_keys { |name, day| [name, day.to_s] }
  end
end
