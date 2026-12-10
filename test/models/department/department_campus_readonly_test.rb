require "test_helper"

class DepartmentCampusReadonlyTest < ActiveSupport::TestCase
  setup do
    @guarapuava = create(:campus, name: "Guarapuava")
    @pato_branco = create(:campus, name: "Pato Branco")
    @department = create(:department, campus: @guarapuava, name: "Biblioteca")
  end

  test "refuses to change the campus of a saved department" do
    assert_raises(ActiveRecord::ReadonlyAttributeError) { @department.update(campus: @pato_branco) }
    assert_raises(ActiveRecord::ReadonlyAttributeError) { @department.campus_id = @pato_branco.id }

    assert_equal @guarapuava, @department.reload.campus
  end

  test "keeps the name editable" do
    assert @department.update(name: "Biblioteca Central")

    assert_equal [ @guarapuava, "Biblioteca Central" ], [ @department.reload.campus, @department.name ]
  end

  test "sets the campus of a new department" do
    department = Department.new(name: "Biblioteca")
    department.campus = @pato_branco

    assert department.save
    assert_equal @pato_branco, department.reload.campus
  end
end
