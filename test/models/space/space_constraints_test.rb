require "test_helper"
require "support/check_violation_assertion"

class SpaceConstraintsTest < ActiveSupport::TestCase
  include CheckViolationAssertion

  test "database rejects a null name and a null description" do
    %i[ name description ].each do |column|
      assert_raises(ActiveRecord::NotNullViolation, "expected #{column} to be required") do
        build(:space, column => nil).save!(validate: false)
      end
    end
  end

  test "database rejects a null campus" do
    assert_raises(ActiveRecord::NotNullViolation) do
      build(:space, campus: nil).save!(validate: false)
    end
  end

  test "database rejects a campus, building, department or usage term that does not exist" do
    %i[ campus_id building_id department_id usage_term_id ].each do |foreign_key|
      assert_raises(ActiveRecord::InvalidForeignKey, "expected #{foreign_key} to be checked") do
        build(:space).tap { |space| space[foreign_key] = 0 }.save!(validate: false)
      end
    end
  end

  test "database rejects a null approval flag and a null status" do
    %i[ requires_approval status ].each do |column|
      assert_raises(ActiveRecord::NotNullViolation, "expected #{column} to be required") do
        build(:space).tap { |space| space[column] = nil }.save!(validate: false)
      end
    end
  end

  test "database rejects an unknown status" do
    space = create(:space)

    assert_check_violation { Space.where(id: space.id).update_all(status: "closed") }
    assert space.reload.available?
  end

  test "database rejects an unavailable space without a reason and a reason on a space that is not unavailable" do
    available = create(:space)
    unavailable = create(:space, :unavailable)

    assert_check_violation { Space.where(id: available.id).update_all(status: "unavailable") }
    assert_check_violation { Space.where(id: available.id).update_all(unavailability_reason: "Sala em reforma") }
    assert_check_violation { Space.where(id: unavailable.id).update_all(unavailability_reason: nil) }
    assert_check_violation { Space.where(id: unavailable.id).update_all(status: "deactivated") }
  end

  test "database rejects a repeated name in the same building, ignoring letter case" do
    space = create(:space, :with_building, name: "Sala 101")

    assert_raises(ActiveRecord::RecordNotUnique) do
      build(:space, campus: space.campus, building: space.building, name: "SALA 101").save!(validate: false)
    end
  end

  test "database accepts the same name in different buildings" do
    space = create(:space, :with_building, name: "Sala 101")
    other_building = create(:building, campus: space.campus)

    assert build(:space, campus: space.campus, building: other_building, name: "Sala 101").save!(validate: false)
  end

  test "database rejects a repeated name without building in the same campus, ignoring letter case" do
    space = create(:space, name: "Planetário")

    assert_raises(ActiveRecord::RecordNotUnique) do
      build(:space, campus: space.campus, name: "PLANETário").save!(validate: false)
    end
  end

  test "database accepts the same name without building in different campi" do
    create(:space, name: "Planetário")

    assert build(:space, name: "Planetário").save!(validate: false)
  end

  test "database accepts the same name with and without building in the same campus" do
    space = create(:space, :with_building, name: "Sala 101")

    assert build(:space, campus: space.campus, name: "Sala 101").save!(validate: false)
  end

  test "database rejects a subspace with its own building" do
    subspace = create(:space, :subspace)

    assert_check_violation { subspace.update_columns(building_id: create(:building).id) }
  end

  test "database rejects a subspace with its own usage term" do
    subspace = create(:space, :subspace)

    assert_check_violation { subspace.update_columns(usage_term_id: create(:usage_term).id) }
  end

  test "database rejects a subspace with its own category" do
    subspace = create(:space, :subspace)

    assert_check_violation { subspace.update_columns(category: "laboratory") }
  end

  test "database rejects a repeated name in the same parent space, ignoring letter case" do
    subspace = create(:space, :subspace, name: "Estação 1")

    assert_raises(ActiveRecord::RecordNotUnique) do
      build(:space, :subspace, parent: subspace.parent, name: "ESTAÇÃO 1").save!(validate: false)
    end
  end

  test "database accepts the same name in different parent spaces of the same campus" do
    laboratory = create(:space, :with_building)
    other_laboratory = create(:space, campus: laboratory.campus, building: laboratory.building)
    create(:space, :subspace, parent: laboratory, name: "Estação 1")

    assert create(:space, :subspace, parent: other_laboratory, name: "Estação 1").persisted?
  end

  test "database rejects an unknown category" do
    space = create(:space, :with_building)

    assert_check_violation { space.update_columns(category: "warehouse") }
  end

  test "database rejects a negative minimum advance" do
    space = create(:space)

    assert_check_violation { space.update_columns(min_advance_hours: -1) }
  end
end
