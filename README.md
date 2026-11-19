# Sistema de controle de hábitos em grupo

## Descrição geral

Em uma plataforma digital, são gerenciados desafios de hábitos em grupo. Cada grupo possui um líder responsável e um conjunto de hábitos diários definidos, que devem ser cumpridos pelos participantes durante um período determinado. Os usuários podem participar de diferentes grupos e registrar diariamente o cumprimento ou não dos hábitos estabelecidos, sendo permitido também o registro retroativo dentro de limites definidos pelo líder.

Os registros das atividades podem ser realizados por meio de descrições textuais ou envio de fotos como forma de comprovação. O sistema calcula automaticamente penalidades com base nas falhas acumuladas, podendo essas regras ser configuradas pelo líder do grupo. Além disso, os participantes podem registrar justificativas para eventuais falhas, como motivos de saúde ou impedimentos. A plataforma também permite o envio de notificações para o grupo sobre atividades realizadas e possibilita o acompanhamento do desempenho individual e coletivo por meio de relatórios.

## Requisitos funcionais ou funcionalidades previstas para a aplicação

### Gerenciamento de usuários e grupos

- Criar grupo (competição)
- Entrar em grupo via convite
- Gerenciar participantes (adicionar/remover)

### Gerenciamento de hábitos

- Associar hábitos ao grupo

### Realizar controle diário

- Registrar cumprimento de hábitos
- Registrar falha de hábitos
- Registrar dias retroativos (limitado pelo líder)
- Adicionar justificativa (doença, machucado, etc.)

### Aplicar sistema de penalidades

- Exibir penalidade individual
- Exibir penalidade total do grupo
- Emitir histórico de falhas

### Notificações quando ocorrer algum evento relacionado ao desafio

- Notificar quando hábito é concluído
- Notificar alterações feitas pelo líder
- Feed de atividades do grupo

### Relatórios

- Ranking de participantes
- Percentual de cumprimento
- Hábitos mais cumpridos e mais falhados
- Dias concluídos com sucesso

## Requisitos de dados

- Usuário
- Competição
- Hábito (Exercício e Leitura)
- Controle diário
- Justificativa
- Penalidade
- Falha
- Pontuação
- Notificação
- Categoria de Exercício

## Organização do projeto

O SQL original foi separado por assunto. Posteriormente, foram adicionadas consultas e índices e aplicadas as correções aprovadas, registradas em [corrigir.md](docs/corrigir.md). As consultas de demonstração da view e da função estão no arquivo de consultas; a chamada de demonstração da procedure permanece junto de sua definição.

| Arquivo | Conteúdo |
| --- | --- |
| [01_tabelas.sql](sql/01_tabelas.sql) | Criação de tabelas e constraints; destino para futuras alterações (o original não contém ALTER TABLE) |
| [02_inserts.sql](sql/02_inserts.sql) | Povoamento das tabelas |
| [03_consultas.sql](sql/03_consultas.sql) | Consultas e exemplos de uso da view e da função |
| [04_indices.sql](sql/04_indices.sql) | Quatro índices simples, um composto e sugestões comentadas |
| [05_views.sql](sql/05_views.sql) | Views de ranking, desempenho e leitura |
| [06_usuarios.sql](sql/06_usuarios.sql) | Comentários sobre usuários e permissões do PostgreSQL, ainda pendentes |
| [07_funcoes.sql](sql/07_funcoes.sql) | Funções de pontuação, pontos perdidos e percentual de cumprimento |
| [08_procedures.sql](sql/08_procedures.sql) | Procedure de notificação e sua chamada de exemplo |
| [09_triggers.sql](sql/09_triggers.sql) | Triggers de validação de datas e notificação de conclusão |
| [compose.yaml](compose.yaml) | Instância local do PostgreSQL 18 |
| [executar-sql.ps1](scripts/executar-sql.ps1) | Inicialização e carga sequencial das tabelas e inserts |

Os números organizam as categorias. Nesta etapa, somente os arquivos 01 e 02 são executados. As consultas que usam a view ou a função dependem da criação desses objetos; não execute todos os arquivos por ordem numérica. A chamada de exemplo da procedure insere uma notificação.

## Modelos

### Modelo conceitual

![Modelo conceitual](docs/modelo-conceitual.jpeg)

### Modelo lógico

[modelo lógico atualizado](docs/modelo-logico.md)

![Modelo lógico original](docs/modelo-logico.jpeg)

## Executar localmente

Pré-requisitos: Docker Desktop iniciado com containers Linux, Docker Compose v2 com suporte a `--wait` e PowerShell. Execute os comandos abaixo na raiz do projeto; o Docker Compose reconhece automaticamente o arquivo [compose.yaml](compose.yaml).

### Primeira execução: criar e preencher o banco

```powershell
.\scripts\executar-sql.ps1
```

O script inicia o PostgreSQL 18, aguarda o banco ficar disponível e executa somente a criação das tabelas e os inserts, nessa ordem, em uma única transação. Se alguma instrução falhar, a carga inteira é revertida.

Execute a carga apenas em um banco vazio. Repetir o script em um banco já carregado falhará porque as tabelas já existem, sem apagar os dados.

### Iniciar o banco nas próximas vezes

```powershell
docker compose up -d
```

Esse comando inicia o container em segundo plano, mantendo os dados existentes. Ele não executa os arquivos SQL; a carga é feita pelo script da primeira execução.

### Conectar ao banco

| Configuração | Valor local |
| --- | --- |
| Host | `localhost` |
| Porta | `5432` |
| Banco | `habitos` |
| Usuário | `habitos` |
| Senha | `habitos_local` |

### Encerrar mantendo os dados

```powershell
docker compose down
```

Para e remove o container e a rede do projeto, mas mantém o volume com os dados. Para subir novamente, use `docker compose up -d`.

### Excluir os dados e começar do zero

```powershell
docker compose down -v
```

Além de remover o container e a rede, esse comando remove o volume e **apaga todos os dados do banco**. Para recriar as tabelas e os inserts depois disso, execute novamente:

```powershell
.\scripts\executar-sql.ps1
```

## Decisões de modelagem e escopo

- **Pontuação:** a relação 1:1 com Controle_diario foi implementada por fusão das tabelas. Os campos de pontuação no controle diário são intencionais.
- **Categorias de exercício:** o relacionamento é muitos para muitos: um exercício pode ter várias categorias e uma categoria pode ter vários exercícios. Classificacao_exercicio representa essa associação. A coluna de categoria diretamente em Exercicio foi removida; os vínculos ficam exclusivamente na tabela associativa.
- **Regras de penalidade:** regras_penalidade representa o número de exercícios necessários não realizados para caracterizar uma falha no dia. Não representa a quantidade de pontos perdidos por exercício.
- **Comprovação:** a descrição textual é obrigatória e serve também como descrição da foto quando houver imagem. A estrutura atual está correta para essa decisão.
- **Autenticação:** este é um projeto acadêmico local, sem autenticação real prevista. As senhas de exemplo serão mantidas como estão.

As triggers validam o período da competição, impedem datas futuras, aplicam o limite retroativo e notificam os participantes ativos quando um controle diário é concluído. Instale-as após os inserts históricos; elas validam novas gravações, sem revisar os dados existentes. Alterações apenas na comprovação ou no status não reaplicam o prazo retroativo. Uma nova transição de não concluído para concluído gera outra notificação.

Convites, penalidades automáticas e demais notificações por evento ficam para uma etapa futura da aplicação. A cobertura diária e os inserts serão analisados com calma nessa etapa.

## Sugestão para uma interface web local

Para este projeto, a sugestão é **HTML, CSS e JavaScript puro, com um pequeno servidor Node.js usando Express e pg**, conectado ao PostgreSQL que já está no Docker da máquina.

O fluxo seria: navegador → servidor local → PostgreSQL local. Um único servidor serviria as páginas e teria poucas rotas para executar consultas SQL e devolver os resultados em JSON. O Express permite [servir os arquivos das páginas](https://expressjs.com/en/starter/static-files.html), e o pg permite [executar consultas SQL com parâmetros](https://node-postgres.com/features/queries).

As telas, filtros e lógica de interação ficariam no JavaScript do frontend. O servidor seria apenas a ponte para o banco, pois uma página comum no navegador não abre uma conexão PostgreSQL diretamente. Não seria necessário ORM, build de frontend ou serviço externo.

Para a apresentação, bastariam uma seleção de usuário, uma lista de competições, o registro diário e uma tela de ranking. Se desejado, a seleção de usuário poderia ter aparência de login demonstrativo, sem implementar autenticação real. Tudo rodaria em localhost, aproveitando o banco existente.

Esta é apenas uma sugestão; nenhuma parte da aplicação web foi implementada.
