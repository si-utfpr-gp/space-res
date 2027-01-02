require "test_helper"

class InstitutionalScheduleSlotReplaceAllTest < ActiveSupport::TestCase
  setup do
    @campus = create(:campus, name: "Guarapuava")
    @author = create(:user, :admin)
  end

  test "replaces the whole schedule" do
    create(:institutional_schedule_slot, weekday: 1, period: "M1")
    create(:institutional_schedule_slot, weekday: 1, period: "M2")

    assert replace_all([ [ 1, "M2" ], [ 0, "N5" ], [ 0, "N5" ] ])

    assert_equal [ [ 0, "N5" ], [ 1, "M2" ] ], saved_slots
  end

  test "refuses an unknown weekday or period and keeps the schedule" do
    create(:institutional_schedule_slot, weekday: 1, period: "M1")

    [ [ 7, "M1" ], [ nil, "M1" ], [ 2, "N6" ], [ 2, nil ] ].each do |unknown|
      assert_no_difference("AuditLog.count") { assert_not replace_all([ [ 2, "M1" ], unknown ]), unknown.inspect }
      assert_equal [ [ 1, "M1" ] ], saved_slots
    end
  end

  test "records the first schedule as registered and the next ones as updated" do
    replace_all([ [ 1, "M1" ] ])
    replace_all([ [ 1, "M2" ] ])
    replace_all([])

    assert_equal %w[ institutional_schedule_registered institutional_schedule_updated institutional_schedule_updated ],
                 AuditLog.order(:id).pluck(:action)
    log = AuditLog.first
    assert_equal [ @campus, "Guarapuava", @author ], [ log.auditable, log.auditable_label, log.user ]
  end

  test "records nothing when nothing changes" do
    replace_all([ [ 1, "M1" ], [ 2, "M1" ] ])

    assert_no_difference("AuditLog.count") { assert replace_all([ [ 2, "M1" ], [ 1, "M1" ] ]) }
  end

  test "accepts the system as the author" do
    assert replace_all([ [ 1, "M1" ] ], author: nil)

    assert_nil AuditLog.sole.user
  end

  test "keeps the schedule when the audit record fails" do
    create(:institutional_schedule_slot, weekday: 1, period: "M1")
    AuditLog.stubs(:record!).raises(ActiveRecord::RecordInvalid)

    assert_raises(ActiveRecord::RecordInvalid) { replace_all([ [ 2, "M2" ] ]) }

    assert_equal [ [ 1, "M1" ] ], saved_slots
  end

  private

    def replace_all(slots, author: @author)
      InstitutionalScheduleSlot.replace_all(slots, campus: @campus, author: author)
    end

    def saved_slots
      InstitutionalScheduleSlot.order(:weekday, :period).pluck(:weekday, :period)
    end
end
