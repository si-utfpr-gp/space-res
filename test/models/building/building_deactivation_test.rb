require "test_helper"

class BuildingDeactivationTest < ActiveSupport::TestCase
  REFUSAL = "Não é possível inativar o bloco porque ele tem ambientes ativos. " \
            "Inative os ambientes ou mova-os para outro bloco antes."

  setup do
    @author = create(:user, :admin)
    @building = create(:building, name: "Bloco B")
  end

  test "deactivates a building without spaces and records it" do
    assert @building.deactivate(author: @author)

    assert @building.reload.inactive?
    log = AuditLog.sole
    assert_equal [ "building_deactivated", @building, "Bloco B", @author ],
                 [ log.action, log.auditable, log.auditable_label, log.user ]
  end

  test "deactivates a building with deactivated spaces only" do
    create(:space, :deactivated, campus: @building.campus, building: @building)

    assert @building.deactivate(author: @author)
    assert @building.reload.inactive?
  end

  test "refuses a building with an available or an unavailable space" do
    [ [], [ :unavailable ] ].each do |traits|
      building = create(:building)
      create(:space, *traits, campus: building.campus, building: building)

      assert_no_difference("AuditLog.count") { assert_not building.deactivate(author: @author) }

      assert_equal [ REFUSAL ], building.errors.full_messages
      assert building.reload.active?
    end
  end

  test "reactivates a building and records it" do
    @building.update!(status: :inactive)

    assert @building.reactivate(author: @author)

    assert @building.reload.active?
    assert_equal [ [ "building_reactivated", @author.id ] ], AuditLog.pluck(:action, :user_id)
  end

  test "repeating a change records nothing" do
    inactive = create(:building, status: :inactive)

    assert_no_difference("AuditLog.count") do
      assert inactive.deactivate(author: @author)
      assert @building.reactivate(author: @author)
    end
  end
end
