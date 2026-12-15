require "rails_helper"

RSpec.describe "Checking fixes one at a time", type: :request do
  let(:resident) { create_resident }
  let!(:concern) do
    create_concern(resident, title: "Call button out of reach").tap do |call_button|
      report_fixed(call_button, recheck_assignee: user_named("Amy"))
    end
  end

  it "needs an account" do
    get resident_quick_check_path(resident)
    expect(response).to redirect_to(sign_in_path)
  end

  context "when Amy, who was asked to check it, is signed in" do
    before { sign_in_to_family(name: "Amy", resident: resident) }

    it "shows one fix with what staff said and large answers" do
      get resident_quick_check_path(resident)

      expect(response.body).to include("Call button out of reach", "Maria R.", "Is it fixed?", "Cup on her right side, half full",
                                       "Yes, fixed", "No, not fixed", "Skip for now", "1 fix left to check")
    end

    it "is offered from the home page and the resident page" do
      get root_path
      expect(response.body).to include("Check fixes for Linda Chen")

      get resident_path(resident)
      expect(response.body).to include("Check fixes now")
    end

    it "saves the answer as a recheck without a visit and moves on" do
      expect do
        post resident_quick_check_path(resident), params: { concern_id: concern.id, result: "verified" }
      end.to change(Recheck, :count).by(1).and change(UsageEvent.where(name: "recheck_recorded"), :count).by(1)

      expect(concern.reload).to be_status_verified
      expect(concern.rechecks.last.visit).to be_nil
      expect(response).to redirect_to(resident_quick_check_path(resident))
      follow_redirect!
      expect(response.body).to include("Saved: Call button out of reach, fixed.", "Nothing left to check right now.")
    end

    it "keeps skipped fixes out of the next screen and through an answer" do
      glasses = create_concern(resident, title: "Glasses not cleaned").tap { |item| report_fixed(item) }

      get resident_quick_check_path(resident, skipped: [concern.id])
      expect(response.body).to include("Glasses not cleaned")
      expect(response.body).not_to include("Call button out of reach")

      post resident_quick_check_path(resident), params: { concern_id: glasses.id, result: "not_verified", skipped: [concern.id] }
      expect(response).to redirect_to(resident_quick_check_path(resident, skipped: [concern.id]))
      follow_redirect!
      expect(response.body).to include("You skipped 1 fix. They stay on your list for next time.")
    end

    it "refuses a result that does not fit the concern" do
      post resident_quick_check_path(resident), params: { concern_id: concern.id, result: "recurred" }

      expect(concern.reload).to be_status_reported_fixed
      follow_redirect!
      expect(response.body).to include("Recurred can&#39;t be recorded while the concern is Reported fixed")
    end
  end

  context "when David, who opened it, is signed in" do
    before { sign_in_as(user_named("David")) }

    it "has nothing for him to check and no quick check button" do
      get resident_quick_check_path(resident)
      expect(response.body).to include("Nothing left to check right now.")

      get resident_path(resident)
      expect(response.body).not_to include("Check fixes now")
    end

    it "turns away an answer for his own concern" do
      expect do
        post resident_quick_check_path(resident), params: { concern_id: concern.id, result: "verified" }
      end.not_to change(Recheck, :count)

      follow_redirect!
      expect(response.body).to include("That fix is not waiting for your check.")
    end
  end

  it "is not open to someone outside the family" do
    sign_in_as(create_user(name: "Stranger"))
    get resident_quick_check_path(resident)
    expect(response).to have_http_status(:not_found)
  end
end
