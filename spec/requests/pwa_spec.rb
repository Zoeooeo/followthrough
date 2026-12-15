require "rails_helper"

RSpec.describe "Adding FollowThrough to a phone's home screen", type: :request do
  it "serves a web app manifest with the app's name and icons" do
    get pwa_manifest_path(format: :json)

    expect(response).to have_http_status(:ok)
    manifest = JSON.parse(response.body)
    expect(manifest).to include("name" => "FollowThrough", "start_url" => "/", "display" => "standalone")
    expect(manifest["icons"].map { |icon| icon["src"] }).to include("/icon-192.png", "/icon-512.png")
  end

  it "links the manifest and the home screen icon from every page" do
    get sign_in_path

    expect(response.body).to include('rel="manifest"', 'href="/manifest.json"', "/apple-touch-icon.png")
  end
end
