require "test_helper"

class Admin::SubspacesFormTest < ActiveSupport::TestCase
  setup do
    @author = create(:user, :admin)
    @space = create(:space, :with_building, min_advance_hours: 24, requires_supervision: true, requires_accompaniment: true)
  end

  test "starts with the reservation rules of the space" do
    form = Admin::SubspacesForm.new(parent: @space)

    assert_equal [ 1, 24, true, false, true ],
                 [ form.quantity, form.min_advance_hours, form.requires_supervision, form.requires_technical_preparation, form.requires_accompaniment ]
  end

  test "creates many equal subspaces, each with its audit record" do
    form = new_form(name: " Estação ", quantity: "20", min_advance_hours: "48", requires_supervision: "0")

    assert_difference({ "@space.subspaces.count" => 20, "AuditLog.count" => 20 }) { assert form.save(author: @author) }

    assert_equal (1..20).map { |number| "Estação #{number}" }, form.subspaces.map(&:name)
    assert_equal [ [ @space.campus_id, "Mesa com computador.", 48, false, true, "available" ] ],
                 @space.subspaces.pluck(:campus_id, :description, :min_advance_hours, :requires_supervision, :requires_accompaniment, :status).uniq
    assert_equal [ [ "space_created", @author.id ] ], AuditLog.pluck(:action, :user_id).uniq
  end

  test "refuses quantities out of the limits" do
    [ "0", "51", "-1", "", "abc" ].each do |quantity|
      form = new_form(quantity: quantity)

      assert_no_difference("Space.count") { assert_not form.save(author: @author), quantity }
      assert_equal [ "Informe uma quantidade de 1 a 50." ], form.errors[:quantity]
    end
    assert new_form(quantity: "50").valid?
  end

  test "refuses blank data with the messages of each field" do
    form = new_form(name: " ", description: "")
    assert_not form.save(author: @author)
    assert_equal [ "Informe o nome dos subambientes." ], form.errors[:name]

    form = new_form(description: "", min_advance_hours: "-1")
    assert_not form.save(author: @author)
    assert_equal [ "Informe a descrição do ambiente." ], form.errors[:description]
    assert_equal [ "Informe um número inteiro de horas, de 0 a 8760." ], form.errors[:min_advance_hours]
  end

  test "refuses a name and a description that are too long, without creating any" do
    form = new_form(name: "a" * 51, description: "b" * 256, quantity: "3")

    assert_no_difference("Space.count") { assert_not form.save(author: @author) }
    assert_equal [ "O nome deve ter no máximo 50 caracteres." ], form.errors[:name]
    assert_equal [ "A descrição deve ter no máximo 255 caracteres." ], form.errors[:description]
  end

  test "counts the number of each subspace in the length of its name" do
    assert_no_difference("Space.count") { assert_not new_form(name: "a" * 50, quantity: "2").save(author: @author) }

    assert_difference("Space.count", 2) { assert new_form(name: "a" * 48, quantity: "2").save(author: @author) }
    assert_equal [ 50 ], @space.subspaces.map { |subspace| subspace.name.length }.uniq
  end

  test "refuses a single repeated name" do
    create(:space, :subspace, parent: @space, name: "Bancada")

    form = new_form(name: "bancada", quantity: 1)

    assert_not form.save(author: @author)
    assert_equal [ "Já existe um subambiente com este nome neste ambiente." ], form.errors[:name]
  end

  test "creates none when one of them fails" do
    form = new_form(quantity: 3)
    @space.stubs(:next_subspace_names).returns([ "Estação 1", "Estação 2", "estação 1" ])

    assert_no_difference([ "Space.count", "AuditLog.count" ]) { assert_not form.save(author: @author) }
    assert_equal [ "Já existe um subambiente com este nome neste ambiente." ], form.errors[:name]
  end

  test "refuses a space deactivated after the form was opened" do
    form = new_form
    Space.find(@space.id).deactivate

    assert_no_difference("Space.count") { assert_not form.save(author: @author) }
    assert_equal [ "O ambiente está desativado. Reative-o antes de adicionar subambientes." ], form.errors[:base]
  end

  private

    def new_form(**attributes)
      Admin::SubspacesForm.new(parent: @space, name: "Estação", quantity: 4, description: "Mesa com computador.", **attributes)
    end
end
