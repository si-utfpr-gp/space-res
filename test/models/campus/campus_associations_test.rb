require "test_helper"

class CampusAssociationsTest < ActiveSupport::TestCase
  subject { build(:campus) }

  should have_many(:buildings).dependent(:restrict_with_error)
  should have_many(:spaces).dependent(:restrict_with_error)
  should have_many(:departments).dependent(:restrict_with_error)

  test "keeps a campus that has buildings and explains why" do
    campus = create(:building).campus

    assert_not campus.destroy
    assert Campus.exists?(campus.id)
    assert_equal [ "Não é possível excluir o campus porque ele tem blocos cadastrados. Exclua-os antes." ],
                 campus.errors.full_messages
  end

  test "keeps a campus that has spaces, even deactivated ones, and explains why" do
    campus = create(:space, :deactivated).campus

    assert_not campus.destroy
    assert Campus.exists?(campus.id)
    assert_equal [ "Não é possível excluir o campus porque ele tem ambientes cadastrados. Exclua-os antes." ],
                 campus.errors.full_messages
  end

  test "keeps a campus that has departments and explains why" do
    campus = create(:department).campus

    assert_not campus.destroy
    assert Campus.exists?(campus.id)
    assert_equal [ "Não é possível excluir o campus porque ele tem departamentos cadastrados. Exclua-os antes." ],
                 campus.errors.full_messages
  end

  test "names the buildings first when a campus has buildings, spaces and departments" do
    campus = create(:space, :with_building).campus
    create(:department, campus:)

    assert_not campus.destroy
    assert_equal [ "Não é possível excluir o campus porque ele tem blocos cadastrados. Exclua-os antes." ],
                 campus.errors.full_messages
  end

  test "names the spaces before the departments" do
    campus = create(:space).campus
    create(:department, campus:)

    assert_not campus.destroy
    assert_equal [ "Não é possível excluir o campus porque ele tem ambientes cadastrados. Exclua-os antes." ],
                 campus.errors.full_messages
  end

  test "deletes a campus without buildings" do
    campus = create(:campus)

    assert campus.destroy
    assert_not Campus.exists?(campus.id)
  end
end
