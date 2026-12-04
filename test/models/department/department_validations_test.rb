require "test_helper"

class DepartmentValidationsTest < ActiveSupport::TestCase
  subject { @department }
  setup do
    @campus = create(:campus, name: "Guarapuava")
    @department = create(:department, campus: @campus, name: "Departamento de Educação")
  end

  should validate_presence_of(:name).with_message("Informe o nome do departamento.")
  # `scoped_to` only recognizes Rails' UniquenessValidator; the tests below cover the campus scope.
  should validate_uniqueness_of(:name).case_insensitive.with_message("Já existe um departamento com este nome neste campus.")

  test "requires a campus" do
    department = build(:department, campus: nil)

    assert_not department.valid?
    assert_includes department.errors[:campus], "Selecione o campus."
  end

  test "rejects a campus that does not exist" do
    department = build(:department, campus: nil, campus_id: 0)

    assert_not department.valid?
    assert_includes department.errors[:campus], "Selecione o campus."
  end

  test "rejects a name with only spaces" do
    department = build(:department, name: "   ")

    assert_not department.valid?
    assert_includes department.errors[:name], "Informe o nome do departamento."
  end

  test "rejects a taken name in upper case with accents in the same campus" do
    assert_name_taken build(:department, campus: @campus, name: "DEPARTAMENTO DE EDUCAÇÃO")
  end

  test "rejects a taken name without accents and cedilla in the same campus" do
    assert_name_taken build(:department, campus: @campus, name: "Departamento de Educacao")
  end

  test "rejects a taken name written without spaces in the same campus" do
    assert_name_taken build(:department, campus: @campus, name: "departamentodeeducacao")
  end

  test "rejects a taken name with punctuation in the same campus" do
    assert_name_taken build(:department, campus: @campus, name: "Departamento-de-Educação.")
  end

  test "accepts the same name in another campus" do
    assert build(:department, campus: create(:campus, name: "Pato Branco"), name: "DEPARTAMENTO DE EDUCAÇÃO").valid?
  end

  test "lets a department change the letter case and accents of its own name" do
    assert @department.update(name: "DEPARTAMENTO DE EDUCACAO")
  end

  test "rejects renaming a department to the name of another department in the same campus" do
    department = create(:department, campus: @campus, name: "Departamento de Extensão")

    assert_not department.update(name: "departamento de educacao")
    assert_includes department.errors[:name], "Já existe um departamento com este nome neste campus."
  end

  private

    def assert_name_taken(department)
      assert_not department.valid?
      assert_includes department.errors[:name], "Já existe um departamento com este nome neste campus."
    end
end
