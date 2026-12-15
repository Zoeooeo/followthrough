Feature: Find my way around as a new user
  As a relative who has never used FollowThrough
  So that I understand what each part is for and can move between them
  I want a short guide and a toolbar that reaches every main page

  Background:
    Given a resident "Linda Chen" exists
    And I am signed in as "Amy"
    And I am in the family of "Linda Chen"

  Scenario: A new user takes the five-step guide
    When I go to the home page
    Then I should see "New to FollowThrough?"
    When I follow "Take the 5-step guide"
    Then I should see "Step 1 of 5"
    And I should see "Make one space for your family"
    When I follow "Next"
    And I follow "Next"
    And I follow "Next"
    And I follow "Next"
    Then I should see "Step 5 of 5"
    And I should see "Check it on your next visit"
    When I press "Finish the guide"
    Then I should see "You can open the guide again any time from Guide at the top of the page."
    And I should not see "New to FollowThrough?"

  Scenario: The toolbar goes from logging a visit to the meeting brief
    Given I am on the new visit page for "Linda Chen"
    When I follow "Brief"
    Then I should see "Staff said vs. family saw"

  Scenario: A relative in two families switches between them from the toolbar
    Given a resident "Robert Kim" exists
    And I am in the family of "Robert Kim"
    When I go to the home page
    Then the toolbar should be showing "Linda Chen"
    When I switch to "Robert Kim" from the toolbar
    Then I should see "Robert Kim"
    And the toolbar should be showing "Robert Kim"
    When I go to the home page
    Then the toolbar should be showing "Robert Kim"
