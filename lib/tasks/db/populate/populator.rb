require "json"

module Db
  class Populator
    DEPARTMENTS = [
      "Departamento Acadêmico de Engenharia",
      "Departamento Acadêmico de Exatas",
      "Coordenação do Curso de Engenharia Civil",
      "Coordenação do Curso de Engenharia Mecânica",
      "Coordenação do Curso de Engenharia Mecatrônica",
      "Coordenação do Curso de Tecnologia em Sistemas para a Internet",
      "Coordenação do Curso de Arquitetura e Urbanismo",
      "Diretoria de Graduação e Educação Profissional",
      "Secretaria de Gestão Acadêmica",
      "Departamento de Registros Acadêmicos",
      "Departamento de Educação",
      "Diretoria de Relações Empresariais e Comunitárias",
      "Departamento de Extensão",
      "Departamento de Estágios e Cursos de Qualificação Profissional",
      "Departamento de Relações Interinstitucionais",
      "Departamento de Apoio e Projetos Tecnológicos",
      "Diretoria de Pesquisa e Pós-Graduação",
      "Núcleo de Acompanhamento Psicopedagógico e Assistência Estudantil",
      "Núcleo de Apoio ao Ensino",
      "Setor de Gestão de Espaços Acadêmicos",
      "Assessoria de Comunicação",
      "Diretoria de Planejamento e Administração",
      "Coordenadoria de Tecnologia da Informação",
      "Coordenação de Gestão de Recursos Humanos",
      "Biblioteca"
    ].freeze

    DEMO_USER_DEPARTMENT = "Coordenação do Curso de Tecnologia em Sistemas para a Internet".freeze

    USAGE_TERM_TITLE = "Termo de uso do laboratório de informática".freeze
    USAGE_TERM_CONTENT = <<~HTML.freeze
      <div>Ao reservar o laboratório de informática, o responsável pela reserva declara que leu e aceita as regras abaixo.</div>
      <ol>
      <li>O uso é permitido somente no horário reservado. O responsável deve chegar no início da reserva e liberar o espaço no horário de término.</li>
      <li>É proibido consumir alimentos e bebidas dentro do laboratório.</li>
      <li>Os computadores não podem ser desconectados, abertos nem ter os cabos trocados. Programas só podem ser instalados com autorização da Coordenadoria de Tecnologia da Informação.</li>
      <li>Ao final do uso, o responsável deve desligar os computadores, o projetor e o ar-condicionado, apagar as luzes e fechar as janelas.</li>
      </ol>
      <div>O responsável responde pelos danos causados ao espaço e aos equipamentos durante a reserva. Problemas encontrados no início do uso devem ser informados ao Setor de Gestão de Espaços Acadêmicos antes de começar a atividade.</div>
    HTML

    # building holds a name; subspaces, the name and how many of them. They all use the same usage term.
    SPACES = [
      { building: "Bloco B", category: :classroom, name: "Sala B101", description: "Sala de aula com 40 carteiras e projetor, no térreo." },
      { building: "Bloco B", category: :classroom, name: "Sala B102", description: "Sala de aula com 35 carteiras, no térreo.",
        status: :unavailable, unavailability_reason: "Sala em reforma" },
      { building: "Bloco B", category: :classroom, name: "Sala B103", description: "Sala unificada com a Sala B101.", status: :deactivated },
      { building: "Bloco C", category: :laboratory, name: "Laboratório de Informática C3", min_advance_hours: 24,
        requires_supervision: true, requires_accompaniment: true, subspaces: [ "Estação", 20 ],
        description: "Laboratório com 20 computadores e projetor, no 1º andar." },
      { building: "Bloco R", category: :auditorium, name: "Auditório", min_advance_hours: 48, requires_technical_preparation: true,
        description: "Auditório com 120 lugares, palco e sistema de som." },
      { building: "Área externa", category: :sports_court, name: "Quadra poliesportiva",
        description: "Quadra coberta, ao lado do estacionamento." },
      { building: "Área externa", category: :auditorium, name: "Planetário", description: "Cúpula com 30 lugares, na entrada do campus." }
    ].freeze

    def call
      reset_records
      setup_campi
      setup_buildings
      setup_departments
      setup_users
      setup_usage_terms
      setup_spaces
      puts "Database populated"
    end

    private

      def reset_records
        # Audit records refuse destroy, and they point to their authors.
        AuditLog.delete_all
        # Subspaces before their spaces.
        Space.where.not(parent_id: nil).destroy_all
        # Spaces first, users before departments and campi last: records in use cannot be destroyed.
        [ Space, Building, User, Department, Campus, UsageTerm ].each(&:destroy_all)
      end

      def seed_plans
        Rake::Task["db:seed"].reenable
        Rake::Task["db:seed"].invoke
      end

      def setup_users
        department = Campus.find_by!(name: "Guarapuava").departments.find_by!(name: DEMO_USER_DEPARTMENT)
        User.create_with(name: "User Demo", password: "123456", password_confirmation: "123456", department: department)
            .find_or_create_by!(email_address: "demo@utfpr.edu.br")

        User.create_with(name: "Admin Demo", password: "123456", password_confirmation: "123456", role: :admin)
            .find_or_create_by!(email_address: "admin@utfpr.edu.br")

        User.create_with(name: "Responsável Demo", password: "123456", password_confirmation: "123456", role: :responsible)
            .find_or_create_by!(email_address: "responsavel@utfpr.edu.br")
      end

      def setup_campi
        Campus.find_or_create_by!(name: "Guarapuava")
      end

      def setup_buildings
        campus = Campus.find_by!(name: "Guarapuava")

        [ "Bloco B", "Bloco C", "Bloco R", "Área externa" ].each do |name|
          campus.buildings.find_or_create_by!(name: name)
        end
      end

      def setup_departments
        campus = Campus.find_by!(name: "Guarapuava")

        DEPARTMENTS.each { |name| campus.departments.find_or_create_by!(name: name) }
      end

      def setup_usage_terms
        UsageTerm.create_with(content: USAGE_TERM_CONTENT).find_or_create_by!(title: USAGE_TERM_TITLE)
      end

      def setup_spaces
        campus = Campus.find_by!(name: "Guarapuava")

        SPACES.each do |attributes|
          space = campus.spaces.new(attributes.except(:building, :subspaces))
          space.building = campus.buildings.find_by!(name: attributes[:building])
          space.usage_term = UsageTerm.find_by!(title: USAGE_TERM_TITLE)
          space.save!(context: :registration)
          setup_subspaces(space, *attributes[:subspaces]) if attributes[:subspaces]
        end
      end

      def setup_subspaces(space, name, quantity)
        space.next_subspace_names(name, quantity).each do |subspace_name|
          space.subspaces.create!(name: subspace_name, campus: space.campus, description: "Mesa com computador.",
                                  **space.slice(*Space::RESERVATION_RULES).symbolize_keys)
        end
      end
  end
end
