Feature: Share a private family space
  As the relative who set up my mother's profile
  So that my siblings can follow up on her care with me
  I want to invite them with a code, keep everyone else out, and remove someone's access when they should no longer see it

  Background:
    Given a resident "Linda Chen" exists
    And "David" is the organizer for "Linda Chen"

  Scenario: The organizer sees the invite code
    Given I am signed in as "David"
    When I go to the family page for "Linda Chen"
    Then I should see the invite code for "Linda Chen"
    And "David" should be listed as "Organizer" in the family
    And I should see "Private to family only."

  Scenario: A relative joins with the invite code
    Given I am signed in as "Amy"
    And I am on the home page
    When I follow "Join with an invite code"
    And I fill in the invite code for "Linda Chen"
    And I press "Join family"
    Then I should see "You joined Linda Chen's family."
    When I go to the family page for "Linda Chen"
    Then "Amy" should be listed as "Relative" in the family

  Scenario: A wrong invite code
    Given I am signed in as "Amy"
    And I am on the join page
    When I fill in "Invite code" with "WRONG123"
    And I press "Join family"
    Then I should see "That invite code doesn't match any family."

  Scenario: Joining a family twice
    Given "Amy" is in the family of "Linda Chen"
    And I am signed in as "Amy"
    And I am on the join page
    When I fill in the invite code for "Linda Chen"
    And I press "Join family"
    Then I should see "You're already in Linda Chen's family."

  Scenario: Someone outside the family cannot see the profile
    Given I am signed in as "Grace"
    When I go to the page for resident "Linda Chen"
    Then I should see "We couldn't find that page."
    And I should not see "Signal Card"

  Scenario: The organizer removes a relative's access
    Given "Amy" is in the family of "Linda Chen"
    And I am signed in as "David"
    And I am on the family page for "Linda Chen"
    When I press "Remove access" for the member "Amy"
    Then I should see "Amy no longer has access to Linda Chen's family space."

  Scenario: Relatives cannot remove anyone's access
    Given "Amy" is in the family of "Linda Chen"
    And I am signed in as "Amy"
    When I go to the family page for "Linda Chen"
    Then I should not see a "Remove access" button

  Scenario: Removing a relative's access opens their waiting recheck to the family
    Given "Amy" is in the family of "Linda Chen"
    And "Linda Chen" has a concern "Water cup out of reach" opened by "David"
    And staff reported "Water cup out of reach" as fixed and assigned the recheck to "Amy"
    And I am signed in as "David"
    And I am on the family page for "Linda Chen"
    When I press "Remove access" for the member "Amy"
    Then I should see "Rechecks assigned to Amy are now open to the rest of the family."
    When I go to the concern page for "Water cup out of reach"
    Then I should see "Not assigned. Anyone except David can check it."

  Scenario: The organizer updates the room after a move
    Given I am signed in as "David"
    And I am on the page for resident "Linda Chen"
    When I follow "Edit profile"
    And I fill in "Care facility" with "Greenview Nursing Home"
    And I fill in "Room" with "305"
    And I press "Save changes"
    Then I should see "Profile updated."
    And I should see "Lives at Greenview Nursing Home, Room 305"

  Scenario: Relatives cannot edit the profile
    Given "Amy" is in the family of "Linda Chen"
    And I am signed in as "Amy"
    When I go to the page for resident "Linda Chen"
    Then I should not see "Edit profile"

  Scenario: The organizer adds who to talk to at the facility
    Given I am signed in as "David"
    And I am on the page for resident "Linda Chen"
    When I follow "Add who to talk to at the facility"
    And I fill in "Name and role" with "Maria R., charge nurse"
    And I fill in "Phone" with "(212) 555-0142"
    And I press "Save changes"
    Then I should see "Talk to Maria R., charge nurse"
