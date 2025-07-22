Feature: Login

  @smoke
  Scenario: Valid login as admin
    Given I launch the app
    And I see the login screen
    When I login as "admin" user
    Then I should land on the dashboard
