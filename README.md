# Sistema de controle de hábitos em grupo

Projeto de Banco de Dados II para acompanhar hábitos em grupo. Cada grupo é uma competição, com um responsável, um período de duração e uma lista de hábitos. Os participantes registram o que fizeram em cada dia e podem consultar sua pontuação e o desempenho do grupo.

O projeto inclui o banco PostgreSQL e o app local **HabitArena**, com interface web conectada ao banco real. O Docker executa o PostgreSQL; Node.js serve a aplicação e executa SQL parametrizado pelo driver `pg`.

## Usar o HabitArena

Requer Node.js 22.9+ e o PostgreSQL do Docker acessível na porta 5432. Na raiz do projeto:

```powershell
npm install
npm run db:seed
npm run dev
```

Abra **http://127.0.0.1:3000**. O executor de carga via Node conecta diretamente ao PostgreSQL, sem depender do executável Docker no PATH. Em um banco já inicializado, ele preserva os dados e não repete a carga. A configuração local padrão é a mesma do Compose; para alterar, copie [.env.example](.env.example) para `.env`. O servidor escuta somente no endereço local.

### Roteiro de apresentação

1. Entre como **Beatriz Lima**, participante da competição **Foco nos Estudos**. A seleção de usuário é uma sessão de demonstração acadêmica, não autenticação por senha.
2. Em **Registrar dia**, marque os hábitos cumpridos e informe uma comprovação. A aplicação chama `registrar_controle_diario`; os pontos, as execuções e a notificação são produzidos no banco. Confira o SQL, os parâmetros e os destinatários retornados.
3. Abra **Notificações**, o histórico e o ranking para verificar os resultados persistidos. Repetir o mesmo usuário, competição e data gera o erro real de unicidade; data futura gera o erro do trigger.
4. Troque para **Julia Costa**, líder de **Foco nos Estudos**. Edite um hábito e consulte o antes/depois em **Auditoria**. O usuário registrado no log é o usuário PostgreSQL (`habitos`), não a identidade escolhida na interface.
5. Na gestão, cadastre hábitos e participantes ou envie uma notificação pela procedure. Criar uma competição torna seu criador o líder dela. A API verifica a propriedade em cada operação de gestão.
6. No **Laboratório SQL**, execute as três views, as três funções e as consultas originais; confira SQL, resultados, tempo e mensagens `NOTICE`. O catálogo também mostra as definições dos objetos instalados, obtidas de `pg_catalog`.
7. Insira uma leitura pela view `leituraV` com um hábito ainda sem leitura. A API executa o INSERT com `SET LOCAL ROLE coordenador_competicao`. Zero horas é rejeitado pelo `WITH CHECK OPTION`; usar um hábito que já possui leitura gera erro de chave primária.

Os formulários usam os objetos SQL existentes; não foram adicionadas tabelas, funções, procedures ou triggers. Falhas e penalidades **não são aplicadas automaticamente** pelo banco atual. A imagem de comprovação é um caminho opcional, não um upload. Justificativas podem ser inseridas para registros próprios, respeitando a unicidade por controle.

### Carga executada e problemas nos scripts originais

A carga básica, os objetos e as chamadas de exemplo foram executados no banco local. O exemplo da Julia já registra o dia atual; use outro participante para demonstrar um novo registro.

- [04_indices.sql](sql/04_indices.sql) cria `idx_participacao_competicao` uma única vez.
- [10_carga_rica.sql](sql/10_carga_rica.sql) usa o código 31 para o primeiro hábito rico, evitando o conflito com o código 16 da carga básica; as referências associadas e a sequência `SERIAL` foram atualizadas. A carga rica é opcional e só deve ser executada ao criar o banco do zero, nunca sobre um banco já populado.
- O banco é **PostgreSQL**, não Microsoft SQL Server/SSMS. Uma migração exigiria reescrever os objetos PL/pgSQL.

### Verificação

```powershell
npm test
```

Os testes usam o PostgreSQL configurado: verificam procedure, funções, notificações, auditoria, rejeição de data futura, inserção pela role na view e todas as consultas do catálogo. As fixtures são revertidas com `ROLLBACK` (sequências podem avançar, comportamento normal do PostgreSQL). Os testes HTTP verificam sessão, CSRF, ausência de senhas nas respostas e bloqueio de alteração por não líder.

O laboratório executa somente consultas previamente cadastradas, não SQL arbitrário. As views e relatórios globais ficam disponíveis aos dois perfis para apresentação acadêmica. As ações de gestão são restritas ao líder da competição, e registro/justificativa usam a identidade da sessão. Não há serviço de autenticação de produção.

## O que está implementado

O banco guarda usuários, participações nas competições, hábitos, registros diários e comprovações. Também há tabelas para justificativas, falhas, penalidades e notificações.

As consultas e views mostram ranking, pontos ganhos e perdidos e percentual de cumprimento. As funções calculam esses valores para um participante. As procedures permitem enviar uma notificação e registrar um dia de atividades.

Os triggers cuidam de algumas regras ao gravar dados:

- Conferem se o hábito e o controle diário pertencem à mesma competição.
- Impedem a troca de competição de um hábito ou controle que já tenha execuções registradas.
- Validam a data do registro: ela precisa estar dentro do período da competição, não pode ser futura e deve respeitar o limite de dias retroativos.
- Notificam os participantes ativos quando um controle diário é finalizado.
- Guardam as alterações dos hábitos em um histórico, incluindo nome, descrição, competição e usuário do banco que fez a mudança.

Convites, aplicação automática de penalidades, notificações de alterações feitas pelo líder e feed de atividades ainda ficam para uma próxima etapa. Ter as tabelas de falhas e penalidades não significa que o banco já gere esses registros sozinho.

## Onde fica cada parte

| Arquivo | Para que serve |
| --- | --- |
| [01_tabelas.sql](sql/01_tabelas.sql) | Cria as tabelas e suas restrições, como chaves, campos obrigatórios e valores únicos. |
| [02_inserts.sql](sql/02_inserts.sql) | Insere os dados básicos de exemplo. |
| [10_carga_rica.sql](sql/10_carga_rica.sql) | Insere um conjunto maior e variado de dados para demonstrações. |
| [03_consultas.sql](sql/03_consultas.sql) | Reúne as consultas e exemplos de uso de views e funções. |
| [04_indices.sql](sql/04_indices.sql) | Cria índices para ajudar nas buscas e junções das consultas. |
| [05_views.sql](sql/05_views.sql) | Cria as views de leitura, ranking e desempenho. |
| [06_usuarios.sql](sql/06_usuarios.sql) | Cria a role de coordenador, concede permissões e lista os acessos. |
| [07_funcoes.sql](sql/07_funcoes.sql) | Calcula pontuação, pontos perdidos e percentual de cumprimento. |
| [08_procedures.sql](sql/08_procedures.sql) | Define as procedures de notificação e registro diário. |
| [09_triggers.sql](sql/09_triggers.sql) | Define as validações automáticas, a auditoria e a notificação de conclusão. |
| [registro_diario.sql](sql/testes/registro_diario.sql) | Testa o registro diário e as regras relacionadas a ele. Não faz parte da carga normal. |
| [compose.yaml](compose.yaml) | Configura o PostgreSQL 18 no Docker. |
| [executar-sql.ps1](scripts/executar-sql.ps1) | Inicia o container e executa a criação e a carga básica na ordem correta. |
| [alimentar-banco.ps1](scripts/alimentar-banco.ps1) | Cria o banco incluindo a carga rica opcional. |

## Como criar o banco

Abra o Docker Desktop com containers Linux e execute os comandos no PowerShell, na pasta do projeto. O script usa Docker Compose v2 com suporte a `--wait`.

### 1. Criar as tabelas e carregar os exemplos

```powershell
.\scripts\executar-sql.ps1
```

O script inicia o PostgreSQL, espera ele ficar disponível e executa os arquivos na ordem de dependência: tabelas, inserts básicos, índices, views, permissões, funções, triggers e procedures. A criação das tabelas e a carga básica rodam na mesma transação; a instalação dos objetos também é transacional. As chamadas de demonstração das procedures são executadas por último.

Essa etapa é para um banco vazio. Repetir a carga depois vai dar erro porque as tabelas já existem.

### 2. Criar o banco com carga rica

```powershell
.\scripts\alimentar-banco.ps1
```

Esse comando usa a mesma sequência do script principal e inclui [10_carga_rica.sql](sql/10_carga_rica.sql) entre os inserts básicos e os triggers. A carga rica fica separada dos demais arquivos e contém usuários, competições, participações, notificações, hábitos, exercícios, controles, falhas e sanções adicionais. Os scripts precisam ser executados em um banco vazio; a criação da role de coordenador pode ser repetida entre bancos no mesmo cluster.

Depois disso, as consultas de [03_consultas.sql](sql/03_consultas.sql) podem ser executadas. A numeração dos arquivos organiza os assuntos, mas a ordem de execução é controlada pelos scripts PowerShell. O arquivo de consultas não entra na criação automática.

### Conexão

| Campo | Valor local |
| --- | --- |
| Host | `localhost` |
| Porta | `5432` |
| Banco | `habitos` |
| Usuário | `habitos` |
| Senha | `habitos_local` |

Para abrir o terminal SQL pelo Docker:

```powershell
docker compose exec postgres psql -U habitos -d habitos
```

Nas próximas vezes, basta iniciar o container:

```powershell
docker compose up -d
```

Para parar, mantendo os dados:

```powershell
docker compose down
```

Se quiser começar do zero, `docker compose down -v` remove também o volume e **apaga os dados do banco**. Depois, repita as duas etapas de criação.

## Como registrar um dia

A procedure está em [08_procedures.sql](sql/08_procedures.sql). Você informa o usuário, a competição, a data, uma descrição e os códigos dos hábitos cumpridos:

```sql
CALL registrar_controle_diario(5, 5, CURRENT_DATE, 'Estudo realizado.', ARRAY[14]);
```

Nesse exemplo, o usuário 5 registra o dia atual na competição 5 e informa que cumpriu o hábito 14. Os outros hábitos dessa competição ficam marcados como não realizados. O exemplo só funciona se a data estiver dentro do período permitido e o usuário participar ativamente da competição.

Para registrar que nenhum hábito foi cumprido, passe `ARRAY[]::INTEGER[]`. O caminho da imagem pode ser informado como sexto argumento; ele é opcional. A descrição é obrigatória.

A procedure cria o controle, grava as execuções e calcula 10 pontos por hábito cumprido, seguindo os dados de exemplo. Só depois finaliza o controle e dispara a notificação. Se alguma parte falhar, toda a chamada é desfeita.

Aqui, `status = TRUE` quer dizer que o registro foi finalizado. Não quer dizer que todos os hábitos foram cumpridos. Um dia com cumprimento parcial, ou mesmo sem nenhum hábito cumprido, também pode ser finalizado.

Não é permitido criar dois controles para o mesmo usuário, competição e data. Essa procedure cria registros novos; ela não edita os anteriores nem calcula falhas, sanções ou descontos automaticamente.

As validações de data dependem dos triggers. A procedure calcula os totais, mas um `INSERT` ou `UPDATE` direto nas tabelas ainda pode informar valores divergentes. Durante a chamada, alterações na tabela de hábitos aguardam o fim da transação para que a lista de hábitos não mude no meio do registro.

## Auditoria e permissões

A auditoria registra todo `UPDATE` de hábito, inclusive quando os valores são mantidos. O usuário salvo no histórico é o usuário conectado ao PostgreSQL, não necessariamente o participante da aplicação.

A role `coordenador_competicao` pode inserir pela view de leitura e consultar as views de ranking e desempenho. Para inserir uma leitura, o hábito correspondente já precisa existir. A role é criada sem senha; um administrador pode demonstrar seus acessos com `SET ROLE coordenador_competicao` e voltar ao usuário anterior com `RESET ROLE`.

Os triggers verificam novas gravações, sem revisar os dados já carregados. Alterar apenas a comprovação ou o status não reaplica o prazo retroativo. Se um controle voltar a não concluído e depois for concluído novamente, outra notificação será criada.

## Para que serve o teste de registro diário

[registro_diario.sql](sql/testes/registro_diario.sql) é um roteiro de testes automatizados. Ele cria dados fictícios em um banco separado e tenta fazer operações válidas e inválidas para conferir as regras.

Por exemplo, ele verifica se um hábito cumprido rende 10 pontos, se participantes inativos deixam de receber notificações e se o banco rejeita datas futuras, registros duplicados e hábitos de outra competição. Também confere o histórico de alterações e simula uma falha na notificação para verificar se o controle e suas execuções são desfeitos juntos.

A função temporária `esperar_erro` ajuda nesses testes: ela executa um comando que deveria falhar e confere a mensagem recebida. Se o comando for aceito quando deveria ser rejeitado, o teste falha.

O arquivo começa com `BEGIN` e termina com `ROLLBACK`. Isso permite criar tabelas e dados para testar e desfazer as alterações ao terminar. Ele não é necessário para usar o sistema e não deve entrar na carga normal do banco.

Para executá-lo, com o container iniciado, crie um banco vazio de testes:

```powershell
docker compose exec -T postgres createdb -U habitos habitos_testes
docker compose exec -T postgres psql -X -U habitos -d habitos_testes --file=/sql/testes/registro_diario.sql
```

O primeiro comando só precisa ser executado uma vez. O segundo pode ser repetido, pois o teste desfaz suas alterações e deixa o banco vazio. Use uma conta administradora e o banco separado indicado no comando. O arquivo usa comandos do `psql`, como `\ir`, para carregar os outros scripts.

O roteiro SQL descrito nesta seção depende da presença do arquivo de testes citado. Os testes de integração implementados em [tests/](tests/) foram executados no PostgreSQL real com `npm test`.

## Decisões do modelo

- A pontuação fica no controle diário porque a relação entre eles é de um para um.
- Um exercício pode ter várias categorias. Os vínculos ficam na tabela de classificação de exercícios.
- `regras_penalidade` representa a quantidade de exercícios necessários não realizados para caracterizar uma falha no dia. Não é o valor de pontos perdidos por exercício.
- A descrição da comprovação é obrigatória e também descreve a foto, quando houver.
- Este é um projeto acadêmico local, sem autenticação real. As senhas dos inserts são exemplos.

## Modelos

### Conceitual

![Modelo conceitual](docs/modelo-conceitual.jpeg)

### Lógico

![Modelo lógico](docs/modelo-logico.jpeg)

## Arquitetura da interface

O navegador usa HTML, CSS e JavaScript em [public/](public/). O servidor [server/index.js](server/index.js) oferece a API Express; [server/db.js](server/db.js) configura o pool PostgreSQL. O catálogo em [server/catalog.js](server/catalog.js) lê as consultas do arquivo SQL original.

Cada gravação responde com o comando SQL parametrizado, parâmetros, mensagens e evidências dos efeitos observados. Nenhuma regra de pontuação ou de disparo de trigger é simulada no navegador.
