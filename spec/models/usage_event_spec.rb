require "rails_helper"

RSpec.describe UsageEvent, type: :model do
  it "records an event as many times as asked" do
    expect { UsageEvent.record("recheck_recorded", count: 2) }.to change(UsageEvent, :count).by(2)
    expect(UsageEvent.pluck(:name).uniq).to eq(["recheck_recorded"])
  end

  it "records nothing for a count of zero" do
    expect { UsageEvent.record("recheck_recorded", count: 0) }.not_to change(UsageEvent, :count)
  end

  it "only accepts known event names" do
    expect(UsageEvent.new(name: "clicked_logo")).not_to be_valid
    expect { UsageEvent.record("clicked_logo") }.to raise_error(ActiveRecord::RecordInvalid)
  end
end
