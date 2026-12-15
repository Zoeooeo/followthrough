Feature: Check fixes one at a time during a visit
  As a relative standing in my mother's room
  So that I can record what I see with one tap on my phone
  I want each reported fix on its own screen with large yes and no answers

  Background:
    Given a resident "Linda Chen" exists
    And I am signed in as "Amy"
    And I am in the family of "Linda Chen"
    And "Linda Chen" has a signal "Thirst"
    And "Linda Chen" has a concern "Water cup out of reach" about "Thirst" opened by "David"
    And staff reported "Water cup out of reach" as fixed and assigned the recheck to "Amy"
    And "Linda Chen" has a concern "Call button out of reach" opened by "David"
    And staff reported "Call button out of reach" as fixed and assigned the recheck to "Amy"

  Scenario: Answer each fix with one tap
    When I go to the home page
    And I follow "Check fixes for Linda Chen"
    Then I should see "Water cup out of reach"
    And I should see "Is it fixed?"
    And I should see "Cup within reach"
    And I should see "2 fixes left to check"
    When I press "No, not fixed"
    Then I should see "Saved: Water cup out of reach, still not fixed."
    And I should see "Call button out of reach"
    And I should see "1 fix left to check"
    When I press "Yes, fixed"
    Then I should see "Nothing left to check right now."
    When I go to the concern page for "Call button out of reach"
    Then the status should be "Verified"
    When I go to the concern page for "Water cup out of reach"
    Then the status should be "Not verified"

  Scenario: Skip a fix and leave it for the next visit
    Given I am on the page for resident "Linda Chen"
    When I follow "Check fixes now"
    And I follow "Skip for now"
    Then I should see "Call button out of reach"
    When I follow "Skip for now"
    Then I should see "You skipped 2 fixes. They stay on your list for next time."
    When I go to the home page
    Then I should see "Water cup out of reach" in my rechecks
    And I should see "Call button out of reach" in my rechecks
