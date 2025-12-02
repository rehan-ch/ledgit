require "test_helper"

class ReportsControllerTest < ActionDispatch::IntegrationTest
  test "should get monthly_person_export" do
    get reports_monthly_person_export_url
    assert_response :success
  end
end
