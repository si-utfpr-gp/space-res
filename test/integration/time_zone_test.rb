require "test_helper"

class TimeZoneTest < ActiveSupport::TestCase
  test "reads a time without a zone as São Paulo time" do
    assert_equal Time.utc(2026, 12, 24, 22, 0), Time.zone.parse("2026-12-24 19:00")
  end

  test "keeps the São Paulo time of a stored record" do
    user = create(:user, created_at: "2026-12-24 23:30")

    assert_equal Date.new(2026, 12, 24), user.reload.created_at.to_date
    assert_equal Time.utc(2026, 12, 25, 2, 30), user.created_at
  end
end
