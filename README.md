# AgroCampo — Acompanhamento de Talhões, Mapas de Satélite e Atividades Agrícolas

Aplicativo móvel e web desenvolvido em **Dart e Flutter** com base no edital `03_Agronegocio - edital.pdf` e no material da disciplina, evoluído com mapeamento por satélite, geolocalização de talhões, agenda operacional, tema escuro e build para Android (APK).

## 1. Objetivo

Centralizar o acompanhamento em campo dos talhões e das atividades agrícolas, permitindo que a equipe identifique rapidamente:
- **O que está plantado** em cada área (cultura, hectares e situação operacional);
- **Onde cada propriedade e talhão está localizado** no terreno, com marcação interativa sobre imagens de satélite e etiquetas visuais;
- **Quando ocorreu o plantio** e **quando a colheita está prevista** (com cálculo de dias restantes ou indicação de atraso);
- **Qual é a condição atual** do talhão (umidade do solo, situação operacional e observações);
- **Quais ocorrências foram registradas** (pragas, doenças, déficit hídrico, clima, manejo);
- **Quais atividades estão agendadas** (vistorias, aplicação de defensivos, manejo) e quais estão em atraso.

---

## 2. Funcionalidades Implementadas

- **Autenticação com validação**: Login e Cadastro com escolha de perfil de acesso, incluindo feedback visual positivo (verde) tanto no acesso imediato quanto quando o Supabase aguarda confirmação de e-mail (`EmailConfirmationRequiredException`).
- **Perfis e permissões**: Controle de acesso aplicado na navegação/UI, na camada de serviço (`PermissionService`) e nas políticas remotas do banco (`Row Level Security` e `GRANT`s explícitos em `app/supabase/schema.sql`).
- **Propriedades com Mapa de Satélite**:
  - Listagem, cadastro e edição de propriedades com geocodificação automática via **API Open-Meteo Geocoding**.
  - **Mapa interativo por satélite (`flutter_map` + ArcGIS World Imagery)** no cadastro/edição e nos cards das propriedades, permitindo clicar diretamente sobre o terreno para ajustar a posição exata da sede e visualizar a etiqueta (*label*) com o nome da propriedade.
- **Talhões, Plantio e Etiquetas no Terreno**:
  - Cadastro e edição vinculados à propriedade, com validação de área (`> 0` e `<= área total da propriedade`) e de datas (`previsão de colheita >= data de plantio`).
  - **Geolocalização do Talhão no Satélite**: Mapa interativo no formulário (`TalhaoFormPage`) centralizado na propriedade selecionada, exibindo a sede e os demais talhões já marcados como referência, permitindo tocar sobre a lavoura para fixar uma etiqueta em tempo real (`Identificação • Cultura`).
  - **Visualização na Tela de Detalhes (`TalhaoDetalhePage`)**: Card dedicado de satélite com pino e etiqueta colorida de acordo com a situação do talhão (`Saudável`, `Em Atenção`, `Crítico` ou `Colhido`).
- **Agenda de Atividades Agrícolas**: Agendamento de vistorias e aplicações de defensivos vinculados ao talhão, com acompanhamento de status (`Agendada`, `Concluída` ou `Atrasada` com contagem de dias) e conclusão rápida na tela de detalhes ou na aba de atividades.
- **Acompanhamento de Campo e Histórico**: Atualização de condição atual (umidade com `Slider`, situação e observações), registro de ocorrências e histórico cronológico por talhão.
- **Busca, Filtros e Ordenação**: Busca textual por identificação/cultura/propriedade, filtros combinados por propriedade, cultura, situação e presença de alertas, além de ordenação (mais recentes, colheita próxima, menor umidade, A-Z).
- **Motor Automático de Alertas (`AlertEngine`)**: Geração e resolução automática de alertas reais vinculados ao talhão.
- **Clima em Tempo Real**: Consulta meteorológica da propriedade via **API Open-Meteo Forecast** na tela de detalhes do talhão.
- **Interface Adaptativa (Modo Claro e Escuro) e Navegação**: Tema de alto contraste (`AgroTheme`), suporte a navegação por mouse/touchpad/setas e `heroTag`s exclusivas nos botões de ação flutuante (`FloatingActionButton`) para navegação fluida entre abas.

---

## 3. Tecnologias Utilizadas

- **Dart 3.14+ / Flutter 3.50+** (`material_ui`, `StatefulWidget`, `ChangeNotifier`, `Navigator.push`/`pop`)
- **`flutter_map` e `latlong2`**: Renderização de mapas interativos, camadas de satélite (*tiles* ArcGIS World Imagery) e marcadores customizados com etiquetas para propriedades e talhões
- **`http`**: Comunicação REST com a API Open-Meteo e com o Supabase (Auth + PostgREST)
- **`shared_preferences`**: Persistência de sessão e modo demonstração local persistido entre reinicializações
- **Supabase (PostgreSQL + GoTrue + PostgREST + RLS)**: Persistência remota estruturada em `app/supabase/schema.sql`
- **Open-Meteo API**: API pública externa para geocodificação de municípios e clima atual em campo
- **ArcGIS REST World Imagery**: Camada de imagens de satélite de alta resolução utilizada nos mapas de propriedades e talhões
- **Android Build (`app-release.apk`) & ngrok**: Geração de pacote instalável para Android e exposição do servidor web local via HTTPS para testes em dispositivos externos

---

## 4. Entidades, Relacionamentos e Regras de Implementação

### Entidades Principais
1. **`AppUser` (`perfis`)**: `id`, `nome`, `email`, `perfil` (`UserRole`).
2. **`Propriedade` (`propriedades`)**: `id`, `nome`, `municipio`, `estado`, `areaTotalHa`, `latitude`, `longitude`, `criadoPor`, `criadoEm`.
3. **`Talhao` (`talhoes`)**: `id`, `propriedadeId` (FK -> `Propriedade`), `identificacao`, `cultura`, `areaHa`, `dataPlantio`, `previsaoColheita`, `umidade`, `situacao`, `observacoes`, `latitude` *(opcional — coordenadas do ponto marcado no satélite)*, `longitude` *(opcional)*, `ultimaAtualizacao`.
4. **`Atividade` (`atividades`)**: `id`, `talhaoId` (FK -> `Talhao`), `propriedadeId` (FK), `titulo`, `tipo` (`vistoria` | `defensivo` | `manejo`), `descricao`, `dataPrevista`, `status` (`agendada` | `concluida`), `criadoEm`, `concluidoEm`.
5. **`RegistroCampo` (`registros_campo`)**: `id`, `talhaoId` (FK -> `Talhao`), `propriedadeId` (FK), `tipo` (`plantio` | `condicao` | `ocorrencia`), `categoriaOcorrencia`, `severidade`, `titulo`, `descricao`, `umidadeRegistrada`, `situacaoRegistrada`, `autorNome`, `autorPerfil`, `criadoEm`.
6. **`Alerta` (`alertas`)**: `id`, `talhaoId` (FK -> `Talhao`), `propriedadeId` (FK), `regra`, `severidade`, `titulo`, `mensagem`, `parametroDisparo`, `ativo`, `criadoEm`, `resolvidoEm`, `resolvidoPor`.
7. **`ClimaInfo`**: `temperaturaC`, `umidadeAr`, `precipitacaoMm`, `ventoKmh`, `descricaoClima`, `atualizadoEm`.

### Regras de Validação (Decisões de Implementação)
- `areaTotalHa > 0` e `areaHa > 0`.
- `areaHa <= propriedade.areaTotalHa` (impede talhão maior que a propriedade cadastrada).
- `previsaoColheita >= dataPlantio` (impede colheita anterior ao plantio).
- `umidade` entre `0%` e `100%`.
- Coordenadas de satélite (`latitude`, `longitude`) obrigatórias na propriedade (via busca automática ou toque no mapa) e opcionais com posicionamento por toque em cada talhão.
- E-mail válido e senha com mínimo de `6` caracteres no login e cadastro.

---

## 5. Perfis e Matriz de Permissões

Matriz de controle operacional aplicada na interface, no `PermissionService` e nas políticas RLS do Supabase:

| Ação | Gestor da Propriedade | Produtor Rural | Agrônomo | Técnico Agrícola |
| :--- | :---: | :---: | :---: | :---: |
| Consultar propriedades, talhões, mapas, histórico e alertas | Sim | Sim | Sim | Sim |
| Cadastrar / editar propriedades e localização da sede | Sim | Sim | Não | Não |
| Cadastrar talhões, editar plantio/cultura e marcar ponto no satélite | Sim | Sim | Sim | Não |
| Atualizar condição atual (umidade/situação) | Sim | Sim | Sim | Sim |
| Registrar ocorrências em campo | Sim | Sim | Sim | Sim |
| Agendar e concluir atividades (vistoria / defensivo) | Sim | Sim | Sim | Sim |
| Resolver / encerrar alertas operacionais | Sim | Não | Sim | Não |

---

## 6. Regra de Alerta Automática (`AlertEngine`)

O motor `app/lib/services/alert_engine.dart` avalia automaticamente os dados reais sempre que um talhão é salvo, uma condição é atualizada ou uma ocorrência é registrada:

1. **Umidade abaixo do limite (`umidade < 35.0%`)**:
   - Dispara alerta de severidade *Média* (`25% <= umidade < 35%`) ou *Alta* (`umidade < 25%`) para talhões não colhidos.
   - Se a umidade retornar para `>= 35%`, o alerta ativo correspondente é automaticamente resolvido.
2. **Ocorrência de Praga ou Doença (`categoria == praga` ou `doenca`)**:
   - Dispara alerta vinculado ao `talhaoId` com a mesma severidade da ocorrência registrada.
3. **Proximidade ou Atraso na Colheita**:
   - Se `0 <= diasParaColheita <= 7` (e situação != `Colhido`), dispara alerta de **Proximidade da Colheita** (*Média* ou *Alta* quando `<= 2` dias).
   - Se `diasParaColheita < 0` (e situação != `Colhido`), dispara alerta de **Colheita em Atraso** (*Alta*).
   - Quando o talhão é marcado como `Colhido`, os alertas de prazo são resolvidos automaticamente.

---

## 7. Integração com APIs e Serviços de Mapa Externos

1. **Open-Meteo Geocoding (`geocoding-api.open-meteo.com/v1/search`)**:
   - Utilizada na tela `PropriedadesPage` (botão *"Buscar coordenadas via API Open-Meteo"*), convertendo município/UF em latitude e longitude reais para centralizar o mapa de satélite.
2. **Open-Meteo Forecast (`api.open-meteo.com/v1/forecast`)**:
   - Utilizada na tela `TalhaoDetalhePage` (componente `ClimaCard`), buscando temperatura, umidade relativa do ar, precipitação, vento e código meteorológico WMO para apoiar decisões de manejo no campo.
3. **ArcGIS World Imagery (`server.arcgisonline.com/ArcGIS/rest/services/World_Imagery`)**:
   - Integrada via `flutter_map` em `PropriedadesPage`, `TalhaoFormPage` e `TalhaoDetalhePage`, fornecendo visualização aérea de satélite para demarcação visual da sede da propriedade e das etiquetas (*labels*) de cada talhão.

---

## 8. WidgetTree Simplificada do Aplicativo

```text
AgroCampoApp (StatelessWidget)
└── MaterialApp (Tema Claro / Escuro)
    └── AnimatedBuilder (escuta AgroController)
        ├── [Não autenticado] LoginPage (StatefulWidget)
        │   └── Scaffold -> SafeArea -> SingleChildScrollView -> Card -> Form
        │       ├── TextFormField (E-mail)
        │       ├── TextFormField (Senha)
        │       ├── ElevatedButton ('Entrar')
        │       └── OutlinedButton ('Criar nova conta') -> Navigator.push(CadastroPage)
        │
        └── [Autenticado] MainShellPage (StatefulWidget)
            └── Scaffold
                ├── IndexedStack
                │   ├── [0] TalhoesListPage
                │   │   └── Scaffold (AppBar, FAB 'fab_talhoes')
                │   │       └── RefreshIndicator -> ListView
                │   │           ├── Row -> Expanded -> ResumoMetricCard (x3)
                │   │           ├── TextField (Busca) + Dropdowns/Chips (Filtros)
                │   │           └── TalhaoCard -> Navigator.push(TalhaoDetalhePage)
                │   │               └── Scaffold -> ListView
                │   │                   ├── Card (Resumo do talhão e situação)
                │   │                   ├── Card (Mapa de Satélite FlutterMap + Label do Talhão)
                │   │                   ├── Row (Botões Atualizar Condição / Ocorrência)
                │   │                   ├── OutlinedButton (Agendar Atividade)
                │   │                   ├── ClimaCard (API Open-Meteo)
                │   │                   ├── Card (Atividades Agendadas / Atrasadas)
                │   │                   ├── AlertaCard (Alertas ativos do talhão)
                │   │                   └── _HistoricoItemCard (Registros em campo)
                │   ├── [1] AtividadesPage
                │   │   └── Scaffold (FAB 'fab_atividades') -> ListView -> Cards de Atividades
                │   ├── [2] AlertasPage
                │   │   └── Scaffold -> RefreshIndicator -> ListView -> SegmentedButton + AlertaCard
                │   ├── [3] PropriedadesPage
                │   │   └── Scaffold (FAB 'fab_propriedades') -> ListView
                │   │       ├── Formulário com FlutterMap (Satélite + Pino da Sede)
                │   │       └── Cards de Propriedades com Mini-Mapa de Satélite
                │   └── [4] PerfilPage
                │       └── Scaffold -> ListView -> CircleAvatar + Tema + Permissões + Logout
                └── NavigationBar (Destinos com Badge de alertas)
```

---

## 9. Estrutura da Pasta e Execução

```text
agro_campo/
├── Abrir AgroCampo.bat                 # Inicia o app localmente no navegador (2 cliques)
├── Abrir AgroCampo Online (ngrok).bat  # Inicia o app + túnel ngrok para outro Wi-Fi/4G
├── README.md                           # Documentação do projeto
└── app/                                # Código-fonte e projeto Flutter completo
    ├── android/                        # Configurações nativas Android (AndroidManifest.xml com permissão INTERNET)
    ├── lib/
    │   ├── config/                     # Configurações de ambiente e Supabase
    │   ├── models/                     # Entidades (Propriedade, Talhao, Atividade, Alerta, RegistroCampo, ClimaInfo)
    │   ├── repositories/               # Implementações Local (SharedPreferences) e Remota (Supabase)
    │   ├── screens/                    # Telas (Login, Cadastro, Talhões, Detalhes, Formulários, Atividades, Alertas, Propriedades, Perfil)
    │   ├── services/                   # AlertEngine, PermissionService, OpenMeteoService
    │   ├── state/                      # Gerenciamento de estado (AgroController)
    │   ├── utils/                      # Formatadores e validações
    │   └── widgets/                    # Componentes reutilizáveis (AgroTheme, ClimaCard, AlertaCard, StatusBadge)
    ├── test/
    ├── supabase/schema.sql
    └── pubspec.yaml
```

### Execução Rápida (2 cliques no Windows)
- **Uso local (`Abrir AgroCampo.bat`)**: Sobe o servidor estático de `app/build/web` em `http://localhost:8085` (já compilado com a conexão Supabase configurada) e abre no navegador padrão.
- **Acesso externo via outro Wi-Fi ou 4G (`Abrir AgroCampo Online (ngrok).bat`)**: Sobe o servidor local e abre um túnel `ngrok` exibindo a URL pública `https://...ngrok-free.dev` para acessar de qualquer celular ou computador enquanto o PC estiver ligado.

---

### Passo 1 — Instalar dependências (desenvolvimento)
```bash
cd app
flutter pub get
```

### Passo 2 — Configurar Supabase (modo remoto)
1. Crie um projeto gratuito no [Supabase](https://supabase.com/).
2. Abra o **SQL Editor** do projeto e execute todo o arquivo `app/supabase/schema.sql` (ele já inclui os `GRANT`s de schema/tabelas para a Data API, evitando erros de permissão quando *"Automatically expose new tables"* não estiver marcado).
3. Caso já tenha criado o banco anteriormente, execute no **SQL Editor** a migração para suporte às coordenadas individuais dos talhões:
   ```sql
   ALTER TABLE talhoes
   ADD COLUMN IF NOT EXISTS latitude double precision,
   ADD COLUMN IF NOT EXISTS longitude double precision;
   ```
4. Em *Authentication -> Providers -> Email*, garanta que o login por e-mail/senha esteja habilitado (para testes imediatos sem confirmação por e-mail, desative temporariamente *"Confirm email"*).
5. Execute o app passando as credenciais via `--dart-define`:
```bash
cd app
flutter run -d chrome --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co --dart-define=SUPABASE_ANON_KEY=SUA_ANON_KEY
```

> **Modo Demonstração Local:** Caso `SUPABASE_URL` e `SUPABASE_ANON_KEY` não sejam informados, o aplicativo opera automaticamente com `LocalAgroRepository` (persistido localmente via `SharedPreferences`), exibindo aviso explícito na interface e permitindo testar os perfis imediatamente (senha padrão demo: `123456`).

### Passo 3 — Gerar APK para Android
1. Certifique-se de que `app/android/app/src/main/AndroidManifest.xml` contém `<uses-permission android:name="android.permission.INTERNET" />` antes da tag `<application>` para permitir a comunicação com o Supabase, API Open-Meteo e mapas de satélite no dispositivo físico.
2. Compile o pacote de instalação:
```bash
cd app
flutter build apk --release
```
O arquivo instalável será gerado em `app/build/app/outputs/flutter-apk/app-release.apk`.

### Passo 4 — Expor via Servidor Web + ngrok (Acesso Externo)
Em dois terminais separados:
```bash
# Terminal 1 (dentro de app/)
flutter run -d web-server --web-port 8081

# Terminal 2 (com ngrok v3.30.0+ autenticado)
ngrok http 8081
```

### Passo 5 — Análise estática e testes
```bash
cd app
flutter analyze
flutter test
```