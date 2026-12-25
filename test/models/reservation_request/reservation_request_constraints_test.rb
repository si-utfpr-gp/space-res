require "test_helper"
require "support/check_violation_assertion"

class ReservationRequestConstraintsTest < ActiveSupport::TestCase
  include CheckViolationAssertion

  test "database rejects periods of different shifts" do
    assert_check_violation { create(:reservation_request, first_period: "M6", last_period: "T1") }
  end

  test "database rejects periods out of order" do
    assert_check_violation { create(:reservation_request, first_period: "M3", last_period: "M1") }
  end

  test "database rejects an unknown status" do
    request = create(:reservation_request)

    assert_check_violation { ReservationRequest.where(id: request.id).update_all("status = 'archived'") }
  end

  test "database rejects a request without justification" do
    assert_raises(ActiveRecord::NotNullViolation) do
      build(:reservation_request, justification: nil).save!(validate: false)
    end
  end

  test "database rejects a denial without a reason" do
    request = create(:reservation_request)

    assert_check_violation { request.update_columns(status: "denied") }
    assert request.update_columns(status: "denied", denial_reason: "Espaço em manutenção.")
  end

  test "database rejects two approved reservations that overlap in the same space" do
    approved = create(:reservation_request, :approved, first_period: "M1", last_period: "M2")
    overlapping = create(:reservation_request, space: approved.space, first_period: "M2", last_period: "M3")

    error = assert_raises(ActiveRecord::StatementInvalid) { overlapping.update!(status: :approved) }
    assert_kind_of PG::ExclusionViolation, error.cause
  end

  test "database accepts several requests under review for the same time" do
    request = create(:reservation_request, :approved)
    create_list(:reservation_request, 2, space: request.space)

    assert_equal 2, ReservationRequest.under_review.where(space: request.space).count
  end

  test "database accepts approved reservations in different periods, dates or spaces" do
    approved = create(:reservation_request, :approved, first_period: "M1", last_period: "M2")

    assert create(:reservation_request, :approved, space: approved.space, first_period: "M3", last_period: "M4").persisted?
    assert create(:reservation_request, :approved, space: approved.space, date: approved.date + 1).persisted?
    assert create(:reservation_request, :approved).persisted?
  end

  test "database rejects deleting a space that has requests" do
    request = create(:reservation_request)

    assert_raises(ActiveRecord::InvalidForeignKey) { request.space.delete }
  end
end
