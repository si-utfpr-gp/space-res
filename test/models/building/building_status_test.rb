require "test_helper"

class BuildingStatusTest < ActiveSupport::TestCase
  test "new buildings are active" do
    assert create(:building).reload.active?
  end
end
