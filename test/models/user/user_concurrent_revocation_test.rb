require "test_helper"

# Two connections must see the data of each other, which the transaction around each test prevents.
class UserConcurrentRevocationTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  setup do
    @first = create(:user, :admin)
    @second = create(:user, :admin)
  end

  teardown do
    @revocation&.join
    AuditLog.delete_all
    User.where(id: [ @first.id, @second.id ]).delete_all
  end

  test "two administrators revoking their own role at once leave one of them" do
    User.transaction do
      assert @first.update_audited({ role: "user" }, author: @first)
      @revocation = Thread.new do
        User.connection_pool.with_connection { User.find(@second.id).update_audited({ role: "user" }, author: @second) }
      end
      wait_until_blocked_or_finished(@revocation)
    end

    assert_not @revocation.value
    assert_equal [ @second ], User.admin.where(id: [ @first.id, @second.id ]).to_a
  end

  private

    def wait_until_blocked_or_finished(thread)
      Timeout.timeout(10) { sleep 0.05 until !thread.alive? || waiting_for_lock? }
    end

    # The snapshot is cleared because PostgreSQL keeps the activity it first read until the transaction ends.
    def waiting_for_lock?
      User.uncached do
        User.lease_connection.execute("SELECT pg_stat_clear_snapshot()")
        User.lease_connection.select_value(<<~SQL)
          SELECT EXISTS (SELECT 1 FROM pg_stat_activity WHERE datname = current_database() AND wait_event_type = 'Lock')
        SQL
      end
    end
end
