require "test_helper"

class DepartmentConstraintsTest < ActiveSupport::TestCase
  test "database rejects a null name" do
    assert_raises(ActiveRecord::NotNullViolation) do
      build(:department, name: nil).save!(validate: false)
    end
  end

  test "database rejects a null campus" do
    assert_raises(ActiveRecord::NotNullViolation) do
      build(:department, campus: nil).save!(validate: false)
    end
  end

  test "database rejects a campus that does not exist" do
    assert_raises(ActiveRecord::InvalidForeignKey) do
      build(:department, campus: nil, campus_id: 0).save!(validate: false)
    end
  end

  test "database rejects a repeated name in the same campus" do
    department = create(:department, name: "Biblioteca")

    assert_raises(ActiveRecord::RecordNotUnique) do
      build(:department, campus: department.campus, name: "Biblioteca").save!(validate: false)
    end
  end

  test "database accepts the same name in different campi" do
    create(:department, name: "Biblioteca")

    assert build(:department, name: "Biblioteca").save!(validate: false)
  end

  test "database rejects deleting a campus that has departments" do
    department = create(:department)

    assert_raises(ActiveRecord::InvalidForeignKey) do
      department.campus.delete
    end
  end
end
