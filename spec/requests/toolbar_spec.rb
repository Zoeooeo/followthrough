require "rails_helper"

RSpec.describe "The toolbar", type: :request do
  def toolbar
    response.body[/<nav class="toolbar.*?<\/nav>/m]
  end

  def toolbar_link_to(path)
    toolbar.scan(/<a [^>]*>/).find { |tag| tag.include?(%(href="#{path}")) }
  end

  it "is not shown to visitors who are signed out" do
    get sign_in_path
    expect(toolbar).to be_nil
  end

  it "offers only Home and Guide before someone has a family" do
    sign_in_as(create_user(name: "Amy"))

    get root_path

    expect(toolbar).to include("Home", "Guide", 'aria-current="page"')
    expect(toolbar).not_to include("Overview", "Brief")
  end

  it "points to the family's pages from the home page" do
    _amy, resident = sign_in_to_family(name: "Amy")

    get root_path

    expect(toolbar).to include(resident.name, resident_path(resident), resident_visits_path(resident),
                               resident_care_concerns_path(resident), resident_brief_path(resident),
                               resident_memberships_path(resident), tour_path)
  end

  it "marks the part of the app on screen, including the pages under it" do
    _amy, resident = sign_in_to_family(name: "Amy")
    concern = create_concern(resident)

    get resident_care_concern_path(resident, concern)

    expect(toolbar_link_to(resident_care_concerns_path(resident))).to include('aria-current="page"')
    expect(toolbar_link_to(resident_path(resident))).not_to include("aria-current")
  end

  it "follows the family on screen when someone belongs to two" do
    amy, first = sign_in_to_family(name: "Amy")
    second = create_resident(name: "Robert Lee")
    add_member(second, amy)

    get resident_path(second)
    expect(toolbar).to include("Robert Lee", resident_brief_path(second))
    expect(toolbar).not_to include(resident_brief_path(first))
  end

  it "uses a family the person belongs to while a new profile is being made" do
    _amy, resident = sign_in_to_family(name: "Amy")

    get new_resident_path

    expect(toolbar).to include(resident_path(resident))
  end
end
