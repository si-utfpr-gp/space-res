require "test_helper"

class SpaceResponsibilityConstraintsTest < ActiveSupport::TestCase
  test "database rejects the same user twice in the same space" do
    responsibility = create(:space_responsibility)

    assert_raises(ActiveRecord::RecordNotUnique) do
      build(:space_responsibility, user: responsibility.user, space: responsibility.space).save!(validate: false)
    end
  end
end
