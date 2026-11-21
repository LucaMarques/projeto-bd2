# Sistema de controle de hábitos em grupo

Projeto de Banco de Dados II para acompanhar hábitos em grupo. Cada grupo é uma competição, com um responsável, um período de duração e uma lista de hábitos. Os participantes registram o que fizeram em cada dia e podem consultar sua pontuação e o desempenho do grupo.

Por enquanto, o projeto é o banco PostgreSQL e seus scripts SQL. Ainda não há uma interface web. O Docker serve para executar o PostgreSQL localmente.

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

Esse comando usa a mesma sequência do script principal e inclui [10_carga_rica.sql](sql/10_carga_rica.sql) entre os inserts básicos e os triggers. A carga rica fica separada dos demais arquivos e contém usuários, competições, participações, notificações, hábitos, exercícios, controles, falhas e sanções adicionais.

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

A auditoria registra alterações nos hábitos quando algum valor realmente muda. O usuário salvo no histórico é o usuário conectado ao PostgreSQL, não necessariamente o participante da aplicação.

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

Os testes foram escritos, mas ainda precisam ser executados no PostgreSQL para confirmar os resultados.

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

## Próxima etapa: interface

Uma possibilidade é fazer as telas com HTML, CSS e JavaScript e usar um servidor Node.js com Express e pg para acessar o PostgreSQL. O navegador enviaria as requisições ao servidor, que executaria as consultas no banco local.

Para a apresentação, as primeiras telas poderiam ser seleção de usuário, lista de competições, registro diário e ranking. Essa interface ainda não foi implementada.
