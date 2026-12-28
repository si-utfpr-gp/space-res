require "test_helper"

class Admin::SpacePresenterTest < ActiveSupport::TestCase
  setup do
    @campus = create(:campus, name: "Guarapuava")
    @building = create(:building, campus: @campus, name: "Bloco B")
  end

  test "shows the building of a space" do
    assert_equal "Bloco B", present(building: @building).building_name
  end

  test "shows a placeholder for a space without building" do
    assert_equal "Sem bloco", present(building: nil).building_name
  end

  test "shows the building and the category of the parent of a subspace" do
    laboratory = create(:space, campus: @campus, building: @building, category: :laboratory)
    presenter = present(parent: laboratory)

    assert_equal [ "Bloco B", "Laboratório" ], [ presenter.building_name, presenter.category_label ]
  end

  test "shows a placeholder for a space without category" do
    assert_equal "Sem categoria", present.category_label
  end

  test "describes the reservation rules" do
    assert_equal [ "Sem antecedência mínima", "Não exigida", "Não precisa", "Não exigido" ], present.reservation_rules.values
    assert_equal [ "1 hora", "Exigida fora do horário institucional", "Precisa de preparação ou acompanhamento técnico", "Exigido" ],
                 present(min_advance_hours: 1, requires_supervision: true, requires_technical_preparation: true, requires_accompaniment: true)
                   .reservation_rules.values
  end

  test "labels each status" do
    assert_equal [ "Disponível", "Indisponível", "Desativado" ],
                 [ build(:space), build(:space, :unavailable), build(:space, :deactivated) ].map { |space| Admin::SpacePresenter.new(space).status_label }
  end

  private

    def present(**attributes)
      Admin::SpacePresenter.new(build(:space, campus: @campus, **attributes))
    end
end
