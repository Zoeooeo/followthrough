require "rails_helper"

RSpec.describe "Usage tracking for Demo Day", type: :request do
  def names
    UsageEvent.order(:id).pluck(:name)
  end

  it "counts a demo that was started" do
    post demo_path
    expect(names).to eq(["demo_started"])
  end

  it "counts a new account but not a failed sign up" do
    post sign_up_path, params: { user: { name: "", email: "bad", password: "short" } }
    expect(names).to be_empty

    post sign_up_path, params: { user: { name: "Amy", email: "amy@example.com", password: "password123",
                                         password_confirmation: "password123" } }
    expect(names).to eq(["signed_up"])
  end

  it "counts an opened concern" do
    _amy, resident = sign_in_to_family(name: "Amy")
    post resident_care_concerns_path(resident),
         params: { care_concern: { title: "Room too cold", fixed_goal: "Window closed at night" } }
    expect(names).to eq(["concern_opened"])
  end

  it "counts a visit and each recheck saved with it" do
    amy, resident = sign_in_to_family(name: "Amy")
    concern = create_concern(resident, opened_by: user_named("David"))
    report_fixed(concern, recheck_assignee: amy)

    post resident_visits_path(resident),
         params: { visit: { visited_on: Date.current.to_s, mood: "okay", rechecks: { concern.id => { result: "verified" } } } }

    expect(names).to eq(%w[visit_logged recheck_recorded])
  end
end
