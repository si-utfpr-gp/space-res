require "test_helper"

class DepartmentOrderedByNameTest < ActiveSupport::TestCase
  test "orders by name" do
    [ "Núcleo de Apoio ao Ensino", "Biblioteca", "Coordenação de Gestão de Recursos Humanos" ]
      .each { |name| create(:department, name: name) }

    assert_equal [ "Biblioteca", "Coordenação de Gestão de Recursos Humanos", "Núcleo de Apoio ao Ensino" ],
                 Department.ordered_by_name.map(&:name)
  end
end
