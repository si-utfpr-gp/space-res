require "test_helper"

class SpaceRegistrationTest < ActiveSupport::TestCase
  setup do
    @author = create(:user, :admin)
    @building = create(:building, name: "Bloco C")
    @usage_term = create(:usage_term)
  end

  test "registers a space and records it" do
    space = new_space(name: "Laboratório C3")

    assert space.save_audited(author: @author)

    log = AuditLog.sole
    assert_equal [ "space_created", space, "Laboratório C3", @author ], [ log.action, log.auditable, log.auditable_label, log.user ]
  end

  test "records an edition, but not a save without changes" do
    space = create_space
    space.name = "Sala 2"
    assert space.save_audited(author: @author)
    assert_equal [ "space_updated" ], AuditLog.pluck(:action)

    assert_no_difference("AuditLog.count") { assert Space.find(space.id).save_audited(author: @author) }
  end

  test "requires building, category and usage term" do
    space = new_space(building: nil, category: nil, usage_term: nil)

    assert_no_difference([ "Space.count", "AuditLog.count" ]) { assert_not space.save_audited(author: @author) }
    assert_equal [ "Selecione um bloco cadastrado." ], space.errors[:building]
    assert_equal [ "Selecione a categoria." ], space.errors[:category]
    assert_equal [ "Selecione um termo de uso cadastrado." ], space.errors[:usage_term]
  end

  test "refuses an unknown category instead of failing" do
    space = new_space(category: "warehouse")

    assert_not space.save_audited(author: @author)
    assert_equal [ "Selecione a categoria." ], space.errors[:category]
  end

  test "refuses an inactive building" do
    @building.update!(status: :inactive)
    space = new_space

    assert_not space.save_audited(author: @author)
    assert_equal [ "Este bloco está inativo. Selecione um bloco ativo." ], space.errors[:building]
  end

  test "refuses a building deactivated after the form was filled" do
    space = new_space
    Building.find(@building.id).update!(status: :inactive)

    assert_not space.save_audited(author: @author)
  end

  test "edits a space that stayed in a building deactivated later, but refuses moving to one" do
    space = create_space(status: :deactivated)
    @building.update!(status: :inactive)
    space.reload.description = "Outra descrição."
    assert space.save_audited(author: @author)

    space.building = create(:building, campus: @building.campus, status: :inactive)
    assert_not space.save_audited(author: @author)
  end

  test "still changes the status of an old space without category and usage term" do
    space = create(:space)

    space.deactivate

    assert space.reload.deactivated?
  end

  test "registers a subspace without building, category and usage term of its own" do
    subspace = new_subspace(create_space)

    assert subspace.save_audited(author: @author)
    assert_equal subspace.parent, subspace.main_space
    assert_equal [ "space_created", "Sala 1 / Estação 1" ], AuditLog.pluck(:action, :auditable_label).sole
  end

  test "refuses a subspace in a deactivated space, but not in an unavailable one" do
    subspace = new_subspace(create_space(status: :deactivated))
    assert_not subspace.save_audited(author: @author)
    assert_equal [ "O ambiente está desativado. Reative-o antes de adicionar subambientes." ], subspace.errors[:base]

    unavailable = create_space(name: "Sala 2", status: :unavailable, unavailability_reason: "Em reforma")
    assert new_subspace(unavailable).save_audited(author: @author)
  end

  test "refuses a subspace inside a subspace" do
    subspace = create(:space, :subspace)

    nested = new_subspace(subspace)

    assert_not nested.save_audited(author: @author)
    assert_equal [ "Um subambiente não pode ser dividido." ], nested.errors[:base]
  end

  test "refuses a repeated name among the subspaces of a space" do
    space = create_space
    new_subspace(space).save_audited(author: @author)

    repeated = new_subspace(space, name: "ESTAÇÃO 1")

    assert_not repeated.save_audited(author: @author)
    assert_equal [ "Já existe um subambiente com este nome neste ambiente." ], repeated.errors[:name]
  end

  test "accepts a minimum advance from zero to one year, in whole hours" do
    [ 0, 24, 8760 ].each { |hours| assert new_space(min_advance_hours: hours).valid?, hours }
    [ -1, 8761, 1.5, nil, "abc" ].each do |hours|
      space = new_space(min_advance_hours: hours)

      assert_not space.valid?, hours.inspect
      assert_equal [ "Informe um número inteiro de horas, de 0 a 8760." ], space.errors[:min_advance_hours]
    end
  end

  test "refuses blank reservation rules instead of leaving them to the database" do
    %i[ requires_supervision requires_technical_preparation requires_accompaniment ].each do |rule|
      space = new_space(rule => "")

      assert_not space.valid?
      assert_equal [ "Informe se esta regra vale para o ambiente." ], space.errors[rule]
    end
  end

  test "numbers new subspaces from one, or after the last one with the same name" do
    space = create_space
    assert_equal [ "Estação 1", "Estação 2", "Estação 3" ], space.next_subspace_names("Estação", 3)

    [ "Estação 2", "ESTAÇÃO 9", "Estação nova", "Bancada 40" ].each { |name| new_subspace(space, name: name).save! }

    assert_equal [ "Estação 10", "Estação 11" ], space.next_subspace_names("Estação", 2)
    assert_equal [ "Estação 10" ], space.next_subspace_names("Estação", 1)
  end

  test "keeps the name as typed for a single subspace that starts no sequence" do
    space = create_space
    new_subspace(space, name: "Bancada").save!

    assert_equal [ "Mesa (A+)" ], space.next_subspace_names("Mesa (A+)", 1)
    assert_equal [ "Bancada" ], space.next_subspace_names("Bancada", 1)
  end

  private

    def new_space(**attributes)
      build(:space, campus: @building.campus, building: @building, usage_term: @usage_term, category: :classroom, name: "Sala 1", **attributes)
    end

    def create_space(**attributes)
      new_space(**attributes).tap(&:save!)
    end

    def new_subspace(parent, **attributes)
      build(:space, parent: parent, campus: parent.campus, name: "Estação 1", **attributes)
    end
end
