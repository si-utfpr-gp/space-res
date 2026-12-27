require "test_helper"

class BuildingDeletionTest < ActiveSupport::TestCase
  RECORDS = %w[ Building.count Space.count SpaceResponsibility.count AuditLog.count ].freeze

  setup do
    @author = create(:user, :admin)
    @building = create(:building, name: "Bloco C")
  end

  test "deletes a building without spaces and records it" do
    assert_difference("Building.count", -1) { assert delete }

    log = AuditLog.sole
    assert_equal [ "building_deleted", "Building", @building.id, "Bloco C", @author ],
                 [ log.action, log.auditable_type, log.auditable_id, log.auditable_label, log.user ]
  end

  test "deletes the deactivated spaces, their subspaces and their responsibles along" do
    laboratory = create_space(name: "Laboratório C1")
    stations = [ "Estação 1", "Estação 2" ].map { |name| create(:space, :deactivated, parent: laboratory, campus: laboratory.campus, name: name) }
    create(:space_responsibility, space: laboratory, user: create(:user, :responsible, name: "Rita Lima"))
    other = create(:space, :with_building)

    assert delete(laboratory, *stations)

    assert_equal [ other ], Space.all
    assert_equal [ other.building ], Building.all
    assert_empty SpaceResponsibility.all
    assert_equal [ [ "building_deleted", "Bloco C" ], [ "responsible_unlinked", "Laboratório C1: Rita Lima" ], [ "space_deleted", "Laboratório C1" ],
                   [ "space_deleted", "Laboratório C1 / Estação 1" ], [ "space_deleted", "Laboratório C1 / Estação 2" ] ],
                 AuditLog.pluck(:action, :auditable_label).sort
  end

  test "deletes active and unavailable spaces without history along" do
    laboratory = create(:space, campus: @building.campus, building: @building)
    station = create(:space, parent: laboratory, campus: laboratory.campus)
    room = create(:space, :unavailable, campus: @building.campus, building: @building)

    assert_difference({ "Building.count" => -1, "Space.count" => -3, "AuditLog.count" => 4 }) do
      assert delete(laboratory, station, room)
    end
  end

  test "refuses requests in any status" do
    space = create_space
    request = create(:reservation_request, space: space)

    ReservationRequest.statuses.each_key do |status|
      request.update!(status: status, denial_reason: "Motivo")

      assert_history_refused space
    end
  end

  test "refuses a scheduled occupation" do
    space = create_space
    create(:scheduled_occupation, space: space)

    assert_history_refused space
  end

  test "refuses the history of a subspace" do
    %i[ reservation_request scheduled_occupation ].each do |record|
      @building = create(:building)
      space = create_space
      station = create(:space, :deactivated, parent: space, campus: space.campus)
      create(record, space: station)

      assert_history_refused space, station
    end
  end

  test "refuses when the spaces are not the ones the administrator saw" do
    space = create_space
    message = "Os ambientes do bloco mudaram. Confira a lista e tente excluir de novo."

    assert_refused message
    assert_refused message, space, create(:space)
  end

  test "undoes everything when a step fails" do
    space = create_space
    create(:space_responsibility, space: space)
    @building.stubs(:destroy!).raises(ActiveRecord::RecordNotDestroyed)

    assert_no_difference(RECORDS) do
      assert_raises(ActiveRecord::RecordNotDestroyed) { delete(space) }
    end
  end

  test "finds the history of many buildings with one query" do
    historic, historic_subspace, free = @building, create(:building), create(:building)
    2.times { create(:reservation_request, space: create(:space, campus: historic.campus, building: historic)) }
    parent = create(:space, campus: historic_subspace.campus, building: historic_subspace)
    create(:scheduled_occupation, space: create(:space, parent: parent, campus: parent.campus))
    create(:space, campus: free.campus, building: free)

    ids = assert_queries_count(1) { Building.ids_with_history([ historic, historic_subspace, free ]) }

    assert_equal [ historic.id, historic_subspace.id ], ids.sort
  end

  private

    def create_space(**attributes)
      create(:space, :deactivated, campus: @building.campus, building: @building, **attributes)
    end

    def delete(*spaces)
      @building.delete_audited(expected_space_ids: spaces.map(&:id), author: @author)
    end

    def assert_refused(message, *spaces)
      assert_no_difference(RECORDS) { assert_not delete(*spaces) }
      assert_equal [ message ], @building.errors.full_messages
    end

    def assert_history_refused(*spaces)
      assert_refused "Não é possível excluir o bloco porque ele tem ambientes com histórico de solicitações ou ocupações.", *spaces
    end
end
