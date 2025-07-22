from behave import given, when, then
from pages.login_page import LoginPage

@given("I launch the app")
def step_impl(context):
    context.login_page = LoginPage(context.driver, context.config_data)

@given("I see the login screen")
def step_impl(context):
    context.login_page.assert_login_screen()

@when('I login as "{role}" user')
def step_impl(context, role):
    context.login_page.login_with_role(role)

@then("I should land on the dashboard")
def step_impl(context):
    context.login_page.assert_dashboard_loaded()
