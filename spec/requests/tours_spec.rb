require "rails_helper"

RSpec.describe "The five-step guide", type: :request do
  let(:amy) { create_user(name: "Amy") }

  it "needs an account" do
    get tour_path
    expect(response).to redirect_to(sign_in_path)
  end

  context "when signed in" do
    before { sign_in_as(amy) }

    it "starts at step one with Next and Skip" do
      get tour_path

      expect(response.body).to include("Step 1 of 5", "Make one space for your family", "Next", "Skip the guide")
      expect(response.body).not_to include(">Back<")
    end

    it "shows a middle step with Back and Next" do
      get tour_path(step: 3)
      expect(response.body).to include("Step 3 of 5", "Open a concern when something isn't right", ">Back<", ">Next<")
    end

    it "keeps the step between one and five" do
      get tour_path(step: 9)
      expect(response.body).to include("Step 5 of 5", "Finish the guide")
      expect(response.body).not_to include("Skip the guide")

      get tour_path(step: "abc")
      expect(response.body).to include("Step 1 of 5")
    end

    it "is offered on the home page until it is finished" do
      get root_path
      expect(response.body).to include("New to FollowThrough?", "Take the 5-step guide")

      patch tour_path

      expect(amy.reload.tour_finished_at).to be_present
      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to eq("You can open the guide again any time from Guide at the top of the page.")
      follow_redirect!
      expect(response.body).not_to include("New to FollowThrough?")
    end
  end
end
