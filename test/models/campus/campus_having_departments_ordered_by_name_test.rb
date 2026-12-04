require "test_helper"

class CampusHavingDepartmentsOrderedByNameTest < ActiveSupport::TestCase
  test "lists the campi with departments and their departments, both in name order" do
    pato_branco = create(:campus, name: "Pato Branco")
    guarapuava = create(:campus, name: "Guarapuava")
    create(:campus, name: "Toledo")
    create(:department, campus: pato_branco, name: "Biblioteca")
    create(:department, campus: guarapuava, name: "Núcleo de Apoio ao Ensino")
    create(:department, campus: guarapuava, name: "Biblioteca")

    campi = Campus.having_departments_ordered_by_name.to_a

    assert_equal [ "Guarapuava", "Pato Branco" ], campi.map(&:name)
    assert_equal [ [ "Biblioteca", "Núcleo de Apoio ao Ensino" ], [ "Biblioteca" ] ],
                 campi.map { |campus| campus.departments.map(&:name) }
    assert campi.all? { |campus| campus.association(:departments).loaded? }
  end
end
