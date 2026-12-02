require "rails_helper"

RSpec.describe ApplicationHelper, type: :helper do
  describe "#topic_name" do
    it "picks a drawing from the words of a concern" do
      expect(helper.topic_name("Water cup out of reach")).to eq("cup")
      expect(helper.topic_name("Glasses not cleaned")).to eq("glasses")
      expect(helper.topic_name("Hearing aid not put in")).to eq("hearing")
      expect(helper.topic_name("Room too cold at night")).to eq("cold")
      expect(helper.topic_name("Left knee hurts")).to eq("pain")
      expect(helper.topic_name("Lunch left untouched")).to eq("meals")
      expect(helper.topic_name("Sheets not changed")).to eq("bedding")
    end

    it "falls back to a note when no word matches, ignoring missing words" do
      expect(helper.topic_name("Call button broken", nil)).to eq("note")
    end
  end

  describe "#concern_tile" do
    it "uses the linked signal when the title says nothing" do
      concern = CareConcern.new(title: "Keeps calling out", signal_item: SignalItem.new(need: "Pain (left knee)"))
      tile = helper.concern_tile(concern, big: true)

      expect(tile).to include('class="tile big"', "background: #fde0dc")
    end

    it "works for a concern without a signal" do
      expect(helper.concern_tile(CareConcern.new(title: "Water cup out of reach"))).to include("background: #fde2c4")
    end
  end

  describe "#signal_tile" do
    it "draws thirst as a water drop and other needs by their words" do
      expect(helper.signal_tile(SignalItem.new(need: "Thirst"))).to include("background: #d6e8fa")
      expect(helper.signal_tile(SignalItem.new(need: "Pain (left knee)"))).to include("background: #fde0dc")
    end
  end

  describe "#avatar" do
    it "gives accounts the four looks in turn" do
      looks = (1..5).map { |id| helper.avatar(User.new(id: id)) }

      expect(looks[0]).to include("#cfe0f3")
      expect(looks[1]).to include("#fde2c4")
      expect(looks[2]).to include("#d9efe0")
      expect(looks[3]).to include("#e9e1f7")
      expect(looks[4]).to eq(looks[0])
    end
  end

  describe "#mood_face" do
    it "draws a different face for each mood" do
      faces = Visit::MOODS.map { |mood| helper.mood_face(mood) }
      expect(faces.uniq.size).to eq(3)
    end
  end

  describe "#empty_state" do
    it "shows the message with a small drawing" do
      expect(helper.empty_state("No visits logged yet.", art: "door")).to include("empty-state", "No visits logged yet.", "<svg")
      expect(helper.empty_state("Nothing here.")).to include("Nothing here.")
    end
  end
end
