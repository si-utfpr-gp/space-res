require "test_helper"
require "support/helpers/breadcrumb_assertions"

class Admin::Campi::InstitutionalSchedulesControllerTest < ActionDispatch::IntegrationTest
  include BreadcrumbAssertions

  setup do
    @admin = create(:user, :admin)
    @campus = create(:campus, name: "Guarapuava")
  end

  test "shows the saved schedule from Monday to Sunday" do
    sign_in @admin
    create(:institutional_schedule_slot, weekday: 6, period: "M3")

    get admin_campus_institutional_schedule_path(@campus)

    assert_response :success
    assert_select "main h1", count: 1, text: "Horário institucional"
    assert_select "#{BREADCRUMBS} li:last-child[aria-current='page']", text: "Horário institucional"
    assert_select "aside nav[aria-label='Menu principal'] a[aria-current='page']", text: /Horário institucional/
    assert_select "input[type=checkbox][name='slots[]']", count: 7 * 17
    assert_equal [ "6-M3" ], css_select("input[name='slots[]'][checked]").map { |box| box["value"] }
    assert_equal %w[ 1 2 3 4 5 6 0 ], css_select("[role=group][aria-label='Dia da semana'] button").map { |button| button["data-day"] }
    assert_no_match(/translation missing/i, response.body)
  end

  test "saves the schedule and stays on the page, on the same day" do
    sign_in @admin

    patch admin_campus_institutional_schedule_path(@campus), params: { slots: %w[ 1-M1 0-N5 ], day: "0" }

    assert_redirected_to admin_campus_institutional_schedule_path(@campus, day: 0)
    assert_equal [ [ 0, "N5" ], [ 1, "M1" ] ], saved_slots
    assert_equal @admin, AuditLog.sole.user
    follow_redirect!
    assert_select "input[name=day][value='0']"
    assert_select "[role=group] button[aria-pressed=true]", text: /Domingo/
  end

  test "clears the schedule when nothing is marked" do
    sign_in @admin
    create(:institutional_schedule_slot)

    patch admin_campus_institutional_schedule_path(@campus)

    assert_redirected_to admin_campus_institutional_schedule_path(@campus)
    assert_empty saved_slots
  end

  test "refuses unknown slots" do
    sign_in @admin
    create(:institutional_schedule_slot, weekday: 1, period: "M1")

    [ "x-M1", "9-M1", "1-M9", "1", "" ].each do |slot|
      patch admin_campus_institutional_schedule_path(@campus), params: { slots: [ slot ] }

      assert_response :unprocessable_content, slot.inspect
      assert_equal [ [ 1, "M1" ] ], saved_slots
    end
  end

  test "only administrators of the campus see or change the schedule" do
    assert_access_refused { assert_redirected_to new_session_path }

    sign_in create(:user)
    assert_access_refused { assert_response :forbidden }

    sign_in @admin
    AdminPolicy.any_instance.stubs(:manage_campus?).with(@campus).returns(false)
    assert_access_refused { assert_response :forbidden }
  end

  private

    def saved_slots
      InstitutionalScheduleSlot.order(:weekday, :period).pluck(:weekday, :period)
    end

    def assert_access_refused
      get admin_campus_institutional_schedule_path(@campus)
      yield
      patch admin_campus_institutional_schedule_path(@campus), params: { slots: [ "1-M1" ] }
      yield
      assert_empty saved_slots
    end
end
