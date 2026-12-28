require "test_helper"
require "support/helpers/breadcrumb_assertions"

class Admin::Campi::SpacesControllerTest < ActionDispatch::IntegrationTest
  include BreadcrumbAssertions

  setup do
    @admin = create(:user, :admin)
    sign_in @admin
    @guarapuava = create(:campus, name: "Guarapuava")
    @pato_branco = create(:campus, name: "Pato Branco")
    @bloco_b = create(:building, campus: @guarapuava, name: "Bloco B")
    @usage_term = create(:usage_term, title: "Termo do laboratório")
  end

  # Listing

  test "lists only the spaces of the campus, ordered by building and name, with the spaces without building last" do
    create(:space, campus: @pato_branco, name: "Sala de Pato Branco")
    bloco_c = create(:building, campus: @guarapuava, name: "Bloco C")
    create(:space, campus: @guarapuava, name: "Planetário")
    create(:space, campus: @guarapuava, building: bloco_c, name: "Sala 1")
    create(:space, campus: @guarapuava, building: @bloco_b, name: "Sala 2")
    create(:space, campus: @guarapuava, building: @bloco_b, name: "Sala 1")

    get admin_campus_spaces_path(@guarapuava)

    assert_response :success
    assert_equal [ [ "Sala 1", "Bloco B" ], [ "Sala 2", "Bloco B" ], [ "Sala 1", "Bloco C" ], [ "Planetário", "Sem bloco" ] ],
                 listed_spaces
    assert_select "a[href='#{new_admin_campus_space_path(@guarapuava)}']", text: "Novo ambiente"
    assert_no_match(/translation missing/i, response.body)
  end

  test "shows the building, the category and the number of subspaces of each space, without listing the subspaces" do
    lab = create(:space, campus: @guarapuava, building: @bloco_b, category: :laboratory, name: "Laboratório")
    2.times { create(:space, parent: lab, campus: @guarapuava) }
    quadra = create(:space, campus: @guarapuava, name: "Quadra")

    get admin_campus_spaces_path(@guarapuava)

    assert_equal [ [ "Laboratório", "Bloco B" ], [ "Quadra", "Sem bloco" ] ], listed_spaces
    { lab => [ "Bloco B", "Laboratório", "2 subambientes" ], quadra => [ "Sem bloco", "Sem categoria", "Sem subambientes" ] }.each do |space, texts|
      assert_select "##{dom_id(space)}" do
        texts.each.with_index(2) { |text, column| assert_select "td:nth-child(#{column})", text: text }
        texts.each { |text| assert_select "td:first-child li", text: text }
      end
    end
  end

  test "marks unavailable and deactivated spaces in the list, in text" do
    available = create(:space, campus: @guarapuava, name: "Sala 1")
    unavailable = create(:space, :unavailable, campus: @guarapuava, name: "Sala 2")
    deactivated = create(:space, :deactivated, campus: @guarapuava, name: "Sala 3")

    get admin_campus_spaces_path(@guarapuava)

    assert_select "##{dom_id(unavailable)} td:first-child span", text: "Indisponível"
    assert_select "##{dom_id(deactivated)} td:first-child span", text: "Desativado"
    assert_select "##{dom_id(available)} td:first-child span", count: 0
  end

  test "links each space to its page and its edit form" do
    space = create(:space, campus: @guarapuava, name: "Sala 1")

    get admin_campus_spaces_path(@guarapuava)

    assert_select "##{dom_id(space)}" do
      assert_select "td:first-child a[href='#{admin_campus_space_path(@guarapuava, space)}']", text: "Sala 1"
      assert_select "a[href='#{admin_campus_space_path(@guarapuava, space)}']", text: "Ver"
      assert_select "a[href='#{edit_admin_campus_space_path(@guarapuava, space)}']", text: "Editar"
    end
  end

  test "shows the list title, subtitle and breadcrumbs" do
    get admin_campus_spaces_path(@guarapuava)

    assert_select "main h1", count: 1, text: "Ambientes"
    assert_select "header p",
                  text: "Gerencie as salas, os laboratórios e os outros ambientes que podem ser reservados."
    assert_breadcrumbs(campus_breadcrumbs, current: "Ambientes")
  end

  test "names the building column Bloco and has no campus column" do
    create(:space, campus: @guarapuava, name: "Sala 1")

    get admin_campus_spaces_path(@guarapuava)

    assert_select "th", text: "Bloco"
    assert_select "th", text: "Localização", count: 0
    assert_select "th", text: "Campus", count: 0
  end

  test "marks the spaces as the current section of the campus menu on the listing, the space pages and the forms" do
    space = create(:space, campus: @guarapuava, name: "Sala 1")

    [ admin_campus_spaces_path(@guarapuava), admin_campus_space_path(@guarapuava, space),
      new_admin_campus_space_path(@guarapuava), edit_admin_campus_space_path(@guarapuava, space) ].each do |path|
      get path

      assert_select "aside nav[aria-label='Menu principal'] a.active[aria-current='page']", { text: /Ambientes/ }, path
    end
  end

  test "shows a message when there are no spaces and keeps the new space action" do
    get admin_campus_spaces_path(@guarapuava)

    assert_response :success
    assert_select "p", text: "Nenhum ambiente cadastrado."
    assert_select "table", count: 0
    assert_select "a[href='#{new_admin_campus_space_path(@guarapuava)}']", text: "Novo ambiente"
  end

  test "shows the empty message when only other campi have spaces" do
    create(:space, campus: @pato_branco, name: "Sala 1")

    get admin_campus_spaces_path(@guarapuava)

    assert_select "p", text: "Nenhum ambiente cadastrado."
    assert_select "table", count: 0
  end

  test "does not run one query per space to list them" do
    create(:space, :with_building, campus: @guarapuava, subspaces: [ build(:space, campus: @guarapuava, name: "Estação 1") ])
    get admin_campus_spaces_path(@guarapuava)
    queries_for_one = count_queries { get admin_campus_spaces_path(@guarapuava) }
    3.times { create(:space, :with_building, campus: @guarapuava, subspaces: [ build(:space, campus: @guarapuava, name: "Estação 1") ]) }

    assert_equal queries_for_one, count_queries { get admin_campus_spaces_path(@guarapuava) }
  end

  # Space page

  test "shows a space with all its data, breadcrumbs and actions" do
    space = create(:space, campus: @guarapuava, building: @bloco_b, category: :laboratory, usage_term: @usage_term, min_advance_hours: 24,
                   requires_supervision: true, name: "Laboratório B3", description: "20 computadores.\n1º andar.")

    get admin_campus_space_path(@guarapuava, space)

    assert_response :success
    assert_select "main h1", count: 1, text: "Laboratório B3"
    assert_select "header p", text: "Dados do ambiente e de como ele é reservado."
    assert_breadcrumbs(spaces_breadcrumbs, current: "Laboratório B3")
    assert_details space_building: "Bloco B", space_category: "Laboratório", space_min_advance_hours: "24 horas",
                   space_requires_supervision: "Exigida fora do horário institucional",
                   space_requires_technical_preparation: "Não precisa", space_requires_accompaniment: "Não exigido"
    assert_select "#space_status", text: /Disponível/
    assert_select "#space_usage_term a[href='#{admin_usage_term_path(@usage_term)}']", text: "Termo do laboratório"
    assert_equal "20 computadores.\n1º andar.", css_select("#space_description").first.text
    assert_select "#space_description.whitespace-pre-line"
    assert_select "a[href='#{edit_admin_campus_space_path(@guarapuava, space)}']", text: "Editar"
    assert_select "form[action='#{admin_campus_space_path(@guarapuava, space)}'][data-turbo-confirm^='Excluir o ambiente Laboratório B3?']" do
      assert_select "button", text: "Excluir"
    end
    assert_no_match(/translation missing/i, response.body)
  end

  test "shows the subspaces of a space in number order, each linked to its page, and offers to add more" do
    space = create(:space, campus: @guarapuava, name: "Laboratório")
    [ "Estação 10", "Estação 2", "Bancada" ].each { |name| create(:space, parent: space, campus: @guarapuava, name: name) }

    get admin_campus_space_path(@guarapuava, space)

    assert_select "#subspaces_count", text: "3 subambientes, que podem ser reservados separadamente."
    assert_equal [ "Bancada", "Estação 2", "Estação 10" ], css_select("#subspaces li a").map { |link| link.text.strip }
    assert_select "#subspaces li a[href='#{admin_campus_space_path(@guarapuava, space.subspaces.first)}']"
    assert_select "#subspaces a[href='#{new_admin_campus_space_subspace_path(@guarapuava, space)}'][data-turbo-frame='modal']",
                  text: "Adicionar subambientes"
  end

  test "asks to reactivate a deactivated space before adding subspaces" do
    get admin_campus_space_path(@guarapuava, create(:space, :deactivated, campus: @guarapuava))

    assert_select "#subspaces", text: /Reative o ambiente para adicionar subambientes./
    assert_select "#subspaces a", count: 0
  end

  test "shows a subspace with its own rules and the data of its space" do
    space = create(:space, campus: @guarapuava, building: @bloco_b, category: :laboratory, usage_term: @usage_term, name: "Laboratório")
    station = create(:space, parent: space, campus: @guarapuava, name: "Estação 1", requires_accompaniment: true)

    get admin_campus_space_path(@guarapuava, station)

    assert_select "header p", text: "Subambiente do Laboratório, com regras de reserva próprias."
    assert_breadcrumbs(spaces_breadcrumbs.merge("Laboratório" => admin_campus_space_path(@guarapuava, space)), current: "Estação 1")
    assert_details space_parent: "Laboratório", space_building: "Bloco B", space_category: "Laboratório",
                   space_min_advance_hours: "Sem antecedência mínima", space_requires_accompaniment: "Exigido"
    assert_select "#space_usage_term a", text: "Termo do laboratório"
    assert_select "#subspaces", count: 0
    assert_no_match(/translation missing/i, response.body)
  end

  test "shows the placeholders of a space registered before the current rules" do
    get admin_campus_space_path(@guarapuava, create(:space, campus: @guarapuava, name: "Quadra"))

    assert_details space_building: "Sem bloco", space_category: "Sem categoria", space_usage_term: "Sem termo de uso"
  end

  test "shows HTML typed in the name and in the description as text" do
    space = create(:space, campus: @guarapuava, name: "<b>Sala</b>", description: "<script>alert(1)</script>")

    get admin_campus_space_path(@guarapuava, space)

    assert_select "main h1", text: "<b>Sala</b>"
    assert_select "#space_description", text: "<script>alert(1)</script>"
    assert_select "#space_description script", count: 0
  end

  test "responds not found for a space or a campus that does not exist" do
    [ admin_campus_space_path(@guarapuava, id: 0), edit_admin_campus_space_path(@guarapuava, id: 0),
      admin_campus_spaces_path(campus_id: 0), new_admin_campus_space_path(campus_id: 0) ].each do |path|
      get path

      assert_response :not_found, path
    end
  end

  test "does not find a space of another campus through this campus" do
    space = create(:space, campus: @pato_branco, name: "Sala 1")

    get admin_campus_space_path(@guarapuava, space)
    assert_response :not_found

    get edit_admin_campus_space_path(@guarapuava, space)
    assert_response :not_found

    patch admin_campus_space_path(@guarapuava, space), params: { space: { name: "Sala 2" } }
    assert_response :not_found

    assert_no_difference("Space.count") { delete admin_campus_space_path(@guarapuava, space) }
    assert_response :not_found

    assert_equal [ @pato_branco, "Sala 1" ], [ space.reload.campus, space.name ]
  end

  # Registration

  test "shows the new space form with the active buildings of the campus and the fields in the order of the task" do
    create(:building, campus: @guarapuava, name: "Bloco A")
    create(:building, campus: @guarapuava, name: "Bloco I", status: :inactive)
    create(:building, campus: @pato_branco, name: "Bloco V")

    get new_admin_campus_space_path(@guarapuava)

    assert_response :success
    assert_select "main h1", count: 1, text: "Novo ambiente"
    assert_select "header p", text: "Depois de salvar, você pode dividir o ambiente em subambientes."
    assert_breadcrumbs(spaces_breadcrumbs, current: "Novo")
    assert_select "form[action='#{admin_campus_spaces_path(@guarapuava)}']" do
      assert_equal %w[ space[building_id] space[category] space[name] space[description] space[usage_term_id] space[min_advance_hours]
                       space[requires_supervision] space[requires_technical_preparation] space[requires_accompaniment] ],
                   css_select("select, input[type='text'], input[type='number'], textarea, input[type='checkbox']").map { |field| field["name"] }
      assert_equal [ "Selecione o bloco", "Bloco A", "Bloco B" ], options_of("space[building_id]")
      assert_equal [ "Selecione a categoria", "Sala de aula", "Laboratório", "Auditório", "Sala de reunião", "Quadra esportiva" ],
                   options_of("space[category]")
      assert_equal [ "Selecione o termo", "Termo do laboratório" ], options_of("space[usage_term_id]")
      assert_select "input[name='space[name]'][placeholder='Ex.: Laboratório de Informática B3']"
      assert_select "input[name='space[min_advance_hours]'][value='0']"
      assert_select "input[type='checkbox'][checked]", count: 0
      assert_select "a[href='#{admin_campus_spaces_path(@guarapuava)}']", text: "Cancelar"
    end
    assert_no_match(/translation missing/i, response.body)
  end

  test "shows quotes and HTML typed in the building names as text" do
    campus = create(:campus, name: %(Campus "Centro"))
    create(:building, campus: campus, name: "<script>alert(1)</script>")

    get new_admin_campus_space_path(campus)

    assert_select "select[name='space[building_id]']" do
      assert_select "option", text: "<script>alert(1)</script>"
      assert_select "script", count: 0
    end
  end

  test "creates a space and shows its page with a confirmation" do
    assert_difference("Space.count", 1) do
      post admin_campus_spaces_path(@guarapuava), params: { space: valid_params(
        category: "laboratory", name: "  Laboratório   B3 ", min_advance_hours: "24", requires_supervision: "1", requires_accompaniment: "0"
      ) }
    end

    space = Space.last
    assert_redirected_to admin_campus_space_path(@guarapuava, space)
    assert_equal [ @guarapuava, @bloco_b, "laboratory", "Laboratório B3", "Térreo", @usage_term, 24, true, false, false, true ],
                 [ space.campus, space.building, space.category, space.name, space.description, space.usage_term, space.min_advance_hours,
                   space.requires_supervision, space.requires_technical_preparation, space.requires_accompaniment, space.available? ]
    assert_equal [ [ "space_created", @admin.id ] ], AuditLog.pluck(:action, :user_id)
    follow_redirect!
    assert_success_toast "Ambiente cadastrado com sucesso."
  end

  test "rejects a space without building, category and usage term" do
    assert_no_difference([ "Space.count", "AuditLog.count" ]) do
      post admin_campus_spaces_path(@guarapuava), params: { space: valid_params(building_id: "", category: "", usage_term_id: "") }
    end

    assert_response :unprocessable_content
    assert_field_error :building_id, "Selecione um bloco cadastrado."
    assert_field_error :category, "Selecione a categoria."
    assert_field_error :usage_term_id, "Selecione um termo de uso cadastrado."
  end

  test "rejects an inactive building and an unknown category sent directly" do
    inactive = create(:building, campus: @guarapuava, status: :inactive)

    assert_no_difference("Space.count") do
      post admin_campus_spaces_path(@guarapuava), params: { space: valid_params(building_id: inactive.id, category: "warehouse") }
    end

    assert_response :unprocessable_content
    assert_field_error :building_id, "Este bloco está inativo. Selecione um bloco ativo."
    assert_field_error :category, "Selecione a categoria."
  end

  test "ignores a parent, a department and an approval sent directly" do
    parent, department = create(:space, campus: @guarapuava), create(:department, campus: @guarapuava)

    post admin_campus_spaces_path(@guarapuava), params: { space: valid_params(parent_id: parent.id, department_id: department.id, requires_approval: "1") }

    space = Space.last
    assert_equal [ "Sala 1", nil, nil, false ], [ space.name, space.parent, space.department, space.requires_approval ]
  end

  test "ignores a forged status or reason when creating and updating a space" do
    post admin_campus_spaces_path(@guarapuava), params: { space: valid_params(status: "deactivated", unavailability_reason: "Sala em reforma") }
    space = Space.last
    assert_equal [ "available", nil ], [ space.status, space.unavailability_reason ]

    space.deactivate
    patch admin_campus_space_path(@guarapuava, space), params: { space: { name: "Sala 2", status: "available" } }

    assert_equal [ "Sala 2", "deactivated" ], [ space.reload.name, space.status ]
  end

  test "ignores a campus sent when creating a space" do
    assert_difference("@guarapuava.spaces.count", 1) do
      post admin_campus_spaces_path(@guarapuava), params: { space: valid_params(campus_id: @pato_branco.id) }
    end

    assert_redirected_to admin_campus_space_path(@guarapuava, Space.last)
    assert_equal @guarapuava, Space.find_by!(name: "Sala 1").campus
    assert_empty @pato_branco.spaces
  end

  test "keeps what was typed when the space is rejected" do
    assert_no_difference("Space.count") do
      post admin_campus_spaces_path(@guarapuava), params: { space: { name: "", description: "Térreo", requires_supervision: "1" } }
    end

    assert_response :unprocessable_content
    assert_select "main h1", text: "Novo ambiente"
    assert_breadcrumbs(spaces_breadcrumbs, current: "Novo")
    assert_select "textarea[name='space[description]']", text: "Térreo"
    assert_select "input[type='checkbox'][name='space[requires_supervision]'][checked]"
  end

  test "rejects a space without a name and keeps the chosen building" do
    assert_no_difference("Space.count") do
      post admin_campus_spaces_path(@guarapuava), params: { space: { building_id: @bloco_b.id, name: "  " } }
    end

    assert_response :unprocessable_content
    assert_field_error :name, "Informe o nome do ambiente."
    assert_select "select[name='space[building_id]'] option[selected][value='#{@bloco_b.id}']"
  end

  test "rejects a space without a description and keeps what was typed" do
    assert_no_difference("Space.count") do
      post admin_campus_spaces_path(@guarapuava), params: { space: { building_id: @bloco_b.id, name: "Sala 1", description: "  " } }
    end

    assert_response :unprocessable_content
    assert_field_error :description, "Informe a descrição do ambiente."
    assert_select "input[name='space[name]'][value='Sala 1']"
    assert_select "select[name='space[building_id]'] option[selected][value='#{@bloco_b.id}']"
  end

  test "rejects a building of another campus, even with the campus of the building sent" do
    bloco_v = create(:building, campus: @pato_branco, name: "Bloco V")

    assert_no_difference("Space.count") do
      post admin_campus_spaces_path(@guarapuava), params: { space: { campus_id: @pato_branco.id, building_id: bloco_v.id, name: "Sala 1" } }
    end

    assert_response :unprocessable_content
    assert_field_error :building_id, "Selecione um bloco cadastrado."
    assert_equal [], Space.pluck(:name)
  end

  test "rejects a building and a usage term that do not exist" do
    assert_no_difference("Space.count") do
      post admin_campus_spaces_path(@guarapuava), params: { space: { name: "Sala 1", building_id: 0, usage_term_id: 0 } }
    end

    assert_response :unprocessable_content
    assert_field_error :building_id, "Selecione um bloco cadastrado."
    assert_field_error :usage_term_id, "Selecione um termo de uso cadastrado."
  end

  test "rejects blank and out of range reservation rules sent directly" do
    assert_no_difference("Space.count") do
      post admin_campus_spaces_path(@guarapuava), params: { space: valid_params(min_advance_hours: "-1", requires_supervision: "") }
    end

    assert_response :unprocessable_content
    assert_field_error :min_advance_hours, "Informe um número inteiro de horas, de 0 a 8760."
    assert_field_error :requires_supervision, "Informe se esta regra vale para o ambiente."
  end

  test "rejects a name already taken in the building and accepts it in another building" do
    create(:space, campus: @guarapuava, building: @bloco_b, name: "Sala 101")
    bloco_c = create(:building, campus: @guarapuava, name: "Bloco C")

    assert_no_difference("Space.count") do
      post admin_campus_spaces_path(@guarapuava), params: { space: { building_id: @bloco_b.id, name: "sala 101" } }
    end
    assert_response :unprocessable_content
    assert_field_error :name, "Já existe um ambiente com este nome neste bloco."

    assert_difference("Space.count", 1) do
      post admin_campus_spaces_path(@guarapuava), params: { space: valid_params(building_id: bloco_c.id, name: "Sala 101") }
    end
  end

  test "registers a space with a name and a description of the maximum length" do
    assert_difference("Space.count", 1) do
      post admin_campus_spaces_path(@guarapuava), params: { space: valid_params(name: "a" * 50, description: "b" * 255) }
    end

    assert_equal [ [ "a" * 50, "b" * 255 ] ], Space.pluck(:name, :description)
  end

  test "rejects a name and a description above the maximum length and keeps what was typed" do
    assert_no_difference("Space.count") do
      post admin_campus_spaces_path(@guarapuava), params: { space: valid_params(name: "a" * 51, description: "b" * 256) }
    end

    assert_response :unprocessable_content
    assert_field_error :name, "O nome deve ter no máximo 50 caracteres."
    assert_field_error :description, "A descrição deve ter no máximo 255 caracteres."
    assert_select "input[name='space[name]'][value='#{"a" * 51}']"
    assert_select "textarea[name='space[description]']", text: "b" * 256
  end

  test "rejects editing a subspace with a name and a description above the maximum length" do
    space = create(:space, :complete, campus: @guarapuava)
    station = create(:space, parent: space, campus: @guarapuava, name: "Estação 1")

    assert_no_changes -> { station.reload.attributes } do
      patch admin_campus_space_path(@guarapuava, station), params: { space: { name: "a" * 51, description: "b" * 256 } }
    end

    assert_response :unprocessable_content
    assert_field_error :name, "O nome deve ter no máximo 50 caracteres."
    assert_field_error :description, "A descrição deve ter no máximo 255 caracteres."
  end

  test "limits the name and the description in the forms of a space and of a subspace" do
    space = create(:space, :complete, campus: @guarapuava)
    station = create(:space, parent: space, campus: @guarapuava)

    [ new_admin_campus_space_path(@guarapuava), edit_admin_campus_space_path(@guarapuava, station) ].each do |path|
      get path
      assert_select "input[name='space[name]'][maxlength='50']"
      assert_select "textarea[name='space[description]'][maxlength='255']"
      assert_select "main form", text: /Até 255 caracteres\./
    end
  end

  # Editing

  test "shows the edit form with the current values, with its building even when inactive" do
    space = create(:space, :deactivated, campus: @guarapuava, building: @bloco_b, category: :laboratory, usage_term: @usage_term,
                   name: "Laboratório B3", description: "20 computadores.", min_advance_hours: 24, requires_supervision: true)
    @bloco_b.update!(status: :inactive)

    get edit_admin_campus_space_path(@guarapuava, space)

    assert_response :success
    assert_select "main h1", count: 1, text: "Editar ambiente"
    assert_select "header p", text: "Altere as informações do ambiente."
    assert_breadcrumbs(spaces_breadcrumbs.merge("Laboratório B3" => admin_campus_space_path(@guarapuava, space)), current: "Editar")
    assert_select "form[action='#{admin_campus_space_path(@guarapuava, space)}']" do
      assert_select "select[name='space[building_id]'] option[selected][value='#{@bloco_b.id}']"
      assert_select "select[name='space[category]'] option[selected][value='laboratory']"
      assert_select "select[name='space[usage_term_id]'] option[selected][value='#{@usage_term.id}']"
      assert_select "input[name='space[name]'][value='Laboratório B3']"
      assert_select "textarea[name='space[description]']", text: "20 computadores."
      assert_select "input[name='space[min_advance_hours]'][value='24']"
      assert_select "input[type='checkbox'][name='space[requires_supervision]'][checked]"
      assert_select "a[href='#{admin_campus_space_path(@guarapuava, space)}']", text: "Cancelar"
    end
    assert_no_match(/translation missing/i, response.body)
  end

  test "updates a space and stays on the form with a confirmation" do
    bloco_c = create(:building, campus: @guarapuava, name: "Bloco C")
    space = create(:space, :complete, campus: @guarapuava, name: "Sala 1")

    patch admin_campus_space_path(@guarapuava, space),
          params: { space: { name: "Sala 2", building_id: bloco_c.id, category: "auditorium", requires_technical_preparation: "1" } }

    assert_response :see_other
    assert_redirected_to edit_admin_campus_space_path(@guarapuava, space)
    space.reload
    assert_equal [ "Sala 2", bloco_c, "auditorium", true ], [ space.name, space.building, space.category, space.requires_technical_preparation ]
    assert_equal [ [ "space_updated", @admin.id ] ], AuditLog.pluck(:action, :user_id)
    follow_redirect!
    assert_success_toast "Ambiente atualizado com sucesso."
  end

  test "asks for the missing data when a space registered before the current rules is edited" do
    space = create(:space, campus: @guarapuava, name: "Quadra")

    patch admin_campus_space_path(@guarapuava, space), params: { space: { name: "Quadra coberta" } }

    assert_response :unprocessable_content
    assert_field_error :category, "Selecione a categoria."
    assert_equal "Quadra", space.reload.name
  end

  test "edits one subspace without touching the others nor the data that comes from its space" do
    space = create(:space, :complete, campus: @guarapuava, name: "Laboratório")
    first, second = [ "Estação 1", "Estação 2" ].map { |name| create(:space, parent: space, campus: @guarapuava, name: name, description: "Mesa") }

    get edit_admin_campus_space_path(@guarapuava, first)
    assert_select "main h1", text: "Editar subambiente"
    assert_select "header p", text: "Altere as informações deste subambiente. Os outros não mudam."
    assert_select "#subspace_parent", text: "Faz parte do ambiente Laboratório e usa o bloco, a categoria e o termo de uso dele."
    assert_select "main form select", count: 0
    assert_no_match(/translation missing/i, response.body)

    assert_no_changes -> { [ second.reload.attributes, space.reload.attributes ] } do
      patch admin_campus_space_path(@guarapuava, first), params: { space: {
        name: "Estação do professor", description: "Mesa com dois monitores", min_advance_hours: "48", requires_supervision: "1",
        building_id: @bloco_b.id, category: "auditorium", usage_term_id: @usage_term.id, parent_id: second.id
      } }
    end

    assert_redirected_to edit_admin_campus_space_path(@guarapuava, first)
    first.reload
    assert_equal [ "Estação do professor", "Mesa com dois monitores", 48, true, nil, nil, nil, space ],
                 [ first.name, first.description, first.min_advance_hours, first.requires_supervision, first.building, first.category,
                   first.usage_term, first.parent ]
    assert_equal [ "Laboratório / Estação do professor" ], AuditLog.pluck(:auditable_label)
  end

  test "confirms the edit of a subspace by its own name" do
    space = create(:space, :complete, campus: @guarapuava)
    station = create(:space, parent: space, campus: @guarapuava, name: "Estação 1")

    patch admin_campus_space_path(@guarapuava, station), params: { space: { name: "Bancada" } }

    assert_redirected_to edit_admin_campus_space_path(@guarapuava, station)
    follow_redirect!
    assert_success_toast "Subambiente atualizado com sucesso."
  end

  test "rejects renaming a subspace to the name of another one" do
    space = create(:space, :complete, campus: @guarapuava)
    first, = [ "Estação 1", "Estação 2" ].map { |name| create(:space, parent: space, campus: @guarapuava, name: name) }

    patch admin_campus_space_path(@guarapuava, first), params: { space: { name: "estação 2" } }

    assert_response :unprocessable_content
    assert_field_error :name, "Já existe um subambiente com este nome neste ambiente."
  end

  test "keeps the status and the reason of a space when it is edited" do
    unavailable = create(:space, :complete, :unavailable, campus: @guarapuava, name: "Sala 1")
    deactivated = create(:space, :complete, :deactivated, campus: @guarapuava, name: "Sala 2")

    patch admin_campus_space_path(@guarapuava, unavailable), params: { space: { name: "Sala 3" } }
    patch admin_campus_space_path(@guarapuava, deactivated), params: { space: { name: "Sala 4" } }

    assert_equal [ "Sala 3", "unavailable", "Sala em reforma" ],
                 [ unavailable.reload.name, unavailable.status, unavailable.unavailability_reason ]
    assert_equal [ "Sala 4", "deactivated" ], [ deactivated.reload.name, deactivated.status ]
  end

  test "rejects renaming a space to a name taken in its building and keeps the saved name in the breadcrumbs" do
    create(:space, campus: @guarapuava, building: @bloco_b, name: "Sala 101")
    space = create(:space, campus: @guarapuava, building: @bloco_b, name: "Sala 102")

    patch admin_campus_space_path(@guarapuava, space), params: { space: { name: "sala 101" } }

    assert_response :unprocessable_content
    assert_select "input[name='space[name]'][value='sala 101']"
    assert_breadcrumbs(spaces_breadcrumbs.merge("Sala 102" => admin_campus_space_path(@guarapuava, space)), current: "Editar")
    assert_field_error :name, "Já existe um ambiente com este nome neste bloco."
    assert_equal "Sala 102", space.reload.name
  end

  test "keeps the campus of a space when another campus is sent" do
    space = create(:space, :complete, campus: @guarapuava, building: @bloco_b, name: "Sala 1")

    patch admin_campus_space_path(@guarapuava, space), params: { space: { campus_id: @pato_branco.id, name: "Sala 2" } }

    assert_redirected_to edit_admin_campus_space_path(@guarapuava, space)
    assert_equal [ @guarapuava, @bloco_b, "Sala 2" ], [ space.reload.campus, space.building, space.name ]
  end

  test "rejects moving a space to a building of another campus" do
    bloco_v = create(:building, campus: @pato_branco, name: "Bloco V")
    space = create(:space, campus: @guarapuava, building: @bloco_b, name: "Sala 1")

    patch admin_campus_space_path(@guarapuava, space), params: { space: { building_id: bloco_v.id } }

    assert_response :unprocessable_content
    assert_field_error :building_id, "Selecione um bloco cadastrado."
    assert_equal [ @guarapuava, @bloco_b ], [ space.reload.campus, space.building ]
  end

  # Deletion

  test "deletes a space in any status and shows a confirmation on the list" do
    spaces = [ create(:space, campus: @guarapuava, name: "Sala 1"), create(:space, :unavailable, campus: @guarapuava, name: "Sala 2"),
               create(:space, :deactivated, campus: @guarapuava, name: "Sala 3") ]

    assert_difference("Space.count", -3) do
      spaces.each { |space| delete admin_campus_space_path(@guarapuava, space) }
    end

    assert_response :see_other
    assert_redirected_to admin_campus_spaces_path(@guarapuava)
    follow_redirect!
    assert_success_toast "Ambiente excluído com sucesso."
    assert_select "p", text: "Nenhum ambiente cadastrado."
  end

  test "reminds that the deletion cannot be undone and that the space can be deactivated instead" do
    space = create(:space, campus: @guarapuava, name: "Sala 1")

    get admin_campus_space_path(@guarapuava, space)

    assert_select "form[action='#{admin_campus_space_path(@guarapuava, space)}']" \
                  "[data-turbo-confirm='Excluir o ambiente Sala 1? A exclusão não pode ser desfeita. " \
                  "Para só tirar o ambiente de uso, desative-o na página do ambiente.']"
  end

  test "refuses to delete a space that has subspaces" do
    space = create(:space, campus: @guarapuava)
    station = create(:space, parent: space, campus: @guarapuava)

    assert_no_difference("Space.count") { delete admin_campus_space_path(@guarapuava, space) }

    assert_redirected_to admin_campus_space_path(@guarapuava, space)
    follow_redirect!
    assert_select "[data-ui--toast-message-type-value='alert']" \
                  "[data-ui--toast-message-text-value='Não é possível excluir o ambiente porque ele tem subambientes. Exclua-os antes.']"

    delete admin_campus_space_path(@guarapuava, station)
    assert_redirected_to admin_campus_space_path(@guarapuava, space)
    assert_not Space.exists?(station.id)
    follow_redirect!
    assert_success_toast "Subambiente excluído com sucesso."
  end

  # Status on the space page

  test "offers to mark an available space as unavailable or to deactivate it, with a confirmation" do
    space = create(:space, campus: @guarapuava, name: "Sala 1")

    get admin_campus_space_path(@guarapuava, space)

    assert_select "#space_status", text: /O ambiente aparece na reserva e pode ser reservado./
    assert_select "#space_unavailability_reason", count: 0
    assert_select "a[href='#{new_admin_campus_space_unavailability_path(@guarapuava, space)}']", text: "Marcar como indisponível"
    assert_select "form[action='#{admin_campus_space_deactivation_path(@guarapuava, space)}']" \
                  "[data-turbo-confirm='Desativar o ambiente Sala 1? Ele deixará de aparecer na reserva. " \
                  "Para impedir as reservas só por um tempo, use \"Marcar como indisponível\".']" do
      assert_select "input[name='_method']", count: 0
      assert_select "button", text: "Desativar"
    end
    assert_select "form[action='#{admin_campus_space_unavailability_path(@guarapuava, space)}']", count: 0
    assert_select "button", text: "Reativar", count: 0
    assert_no_match(/translation missing/i, response.body)
  end

  test "shows the reason of an unavailable space and offers to change it, end it or deactivate the space" do
    space = create(:space, :unavailable, campus: @guarapuava, name: "Sala 1")

    get admin_campus_space_path(@guarapuava, space)

    assert_select "#space_status", text: /Indisponível/
    assert_select "#space_status", text: /mas não pode ser reservado/
    assert_select "#space_unavailability_reason", text: /Motivo:\s+Sala em reforma/
    assert_select "#space_status a[href='#{edit_admin_campus_space_unavailability_path(@guarapuava, space)}']", text: "Alterar motivo"
    assert_select "form[action='#{admin_campus_space_unavailability_path(@guarapuava, space)}']" do
      assert_select "input[name='_method'][value='delete']"
      assert_select "button", text: "Tornar disponível"
    end
    assert_select "form[action='#{admin_campus_space_deactivation_path(@guarapuava, space)}'] button", text: "Desativar"
    assert_select "a", text: "Marcar como indisponível", count: 0
    assert_no_match(/translation missing/i, response.body)
  end

  test "offers only to reactivate a deactivated space" do
    space = create(:space, :deactivated, campus: @guarapuava, name: "Sala 1")

    get admin_campus_space_path(@guarapuava, space)

    assert_select "#space_status", text: /Desativado/
    assert_select "#space_status", text: /O ambiente não aparece na reserva. O cadastro continua guardado./
    assert_select "form[action='#{admin_campus_space_deactivation_path(@guarapuava, space)}']" do
      assert_select "input[name='_method'][value='delete']"
      assert_select "button", text: "Reativar"
    end
    assert_select "button", text: "Desativar", count: 0
    assert_select "button", text: "Tornar disponível", count: 0
    assert_select "a", text: "Marcar como indisponível", count: 0
    assert_no_match(/translation missing/i, response.body)
  end

  private

    def valid_params(**changes)
      { building_id: @bloco_b.id, category: "classroom", name: "Sala 1", description: "Térreo", usage_term_id: @usage_term.id }.merge(changes)
    end

    def options_of(name)
      css_select("select[name='#{name}'] > option").map { |option| option.text.strip }
    end

    def assert_details(texts)
      texts.each { |id, text| assert_select "#space_details ##{id}", text: text }
    end

    def campus_breadcrumbs
      { "Dashboard" => users_root_path }
    end

    def spaces_breadcrumbs
      campus_breadcrumbs.merge("Ambientes" => admin_campus_spaces_path(@guarapuava))
    end

    def listed_spaces
      css_select("tbody tr").map do |row|
        [ row.at_css("td:first-child a").text.strip, row.at_css("td:nth-child(2)").text.strip ]
      end
    end

    # The form builder renders each field and its errors inside a wrapper named after the field.
    def assert_field_error(attribute, message)
      assert_select ".space_#{attribute} p.text-red-600", text: message
    end

    def assert_success_toast(message)
      assert_select "[data-controller='ui--toast'][data-ui--toast-message-type-value='success']" \
                    "[data-ui--toast-message-text-value='#{message}']"
    end

    # Counts cached queries too: the query cache outlives a request in tests, and a query run once per
    # space still shows up, cached or not.
    def count_queries(&block)
      count = 0
      counter = ->(*, payload) { count += 1 unless payload[:name] == "SCHEMA" }
      ActiveSupport::Notifications.subscribed(counter, "sql.active_record", &block)
      count
    end
end
