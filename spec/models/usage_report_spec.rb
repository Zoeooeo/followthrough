require "rails_helper"

RSpec.describe UsageReport, type: :model do
  def event(name, on:)
    travel_to(on.in_time_zone.change(hour: 12)) { UsageEvent.record(name) }
  end

  it "counts each event per day from the first event to today, with zeros on quiet days" do
    event("demo_started", on: Date.new(2026, 11, 28))
    event("demo_started", on: Date.new(2026, 11, 28))
    event("visit_logged", on: Date.new(2026, 11, 30))

    report = UsageReport.new(to: Date.new(2026, 11, 30))

    expect(report.from).to eq(Date.new(2026, 11, 28))
    expect(report.rows).to eq([
      [Date.new(2026, 11, 28), 2, 0, 0, 0, 0],
      [Date.new(2026, 11, 29), 0, 0, 0, 0, 0],
      [Date.new(2026, 11, 30), 0, 0, 0, 1, 0]
    ])
  end

  it "can start from a chosen day" do
    event("signed_up", on: Date.new(2026, 11, 1))

    report = UsageReport.new(from: Date.new(2026, 11, 29), to: Date.new(2026, 11, 30))

    expect(report.rows.map(&:first)).to eq([Date.new(2026, 11, 29), Date.new(2026, 11, 30)])
    expect(report.rows.flat_map { |row| row.drop(1) }).to all(eq(0))
  end

  it "covers just today when nothing has happened yet" do
    report = UsageReport.new(to: Date.new(2026, 11, 30))
    expect(report.rows).to eq([[Date.new(2026, 11, 30), 0, 0, 0, 0, 0]])
  end

  it "prints CSV with a header row" do
    event("concern_opened", on: Date.new(2026, 11, 30))

    csv = UsageReport.new(to: Date.new(2026, 11, 30)).to_csv

    expect(csv).to eq("date,demo_started,signed_up,concern_opened,visit_logged,recheck_recorded\n" \
                      "2026-11-30,0,0,1,0,0\n")
  end
end
