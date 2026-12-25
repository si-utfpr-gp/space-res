# PostgreSQL refuses every command after an error in the same transaction. The savepoint keeps the
# transaction of the test usable, so a test can try several invalid writes.
module CheckViolationAssertion
  def assert_check_violation(message = nil, &write)
    assert_raises(*[ ActiveRecord::CheckViolation, message ].compact) do
      ActiveRecord::Base.transaction(requires_new: true, &write)
    end
  end
end
