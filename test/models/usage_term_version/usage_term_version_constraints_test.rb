require "test_helper"

class UsageTermVersionConstraintsTest < ActiveSupport::TestCase
  test "database rejects a version without usage term, title or content" do
    usage_term = create(:usage_term)

    %i[ usage_term title content ].each do |attribute|
      assert_raises(ActiveRecord::NotNullViolation, "expected #{attribute} to be required") do
        build(:usage_term_version, usage_term: usage_term, title: "Termo", attribute => nil).save!(validate: false)
      end
    end
  end
end
