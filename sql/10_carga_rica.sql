-- Carga rica opcional. Deve ser executada depois de 02_inserts.sql e antes
-- de 09_triggers.sql, pois contém registros históricos de competições.

INSERT INTO Usuario (codigo_usuario, nome_usuario, email_usuario, senha_usuario) VALUES
 (14, 'Aline Rocha', 'aline.rocha@gmail.com', 'carga140'),
 (15, 'Bruno Nascimento', 'bruno.nascimento@gmail.com', 'carga141'),
 (16, 'Camila Freitas', 'camila.freitas@gmail.com', 'carga142'),
 (17, 'Diego Castro', 'diego.castro@gmail.com', 'carga143'),
 (18, 'Eduarda Melo', 'eduarda.melo@gmail.com', 'carga144'),
 (19, 'Felipe Barros', 'felipe.barros@gmail.com', 'carga145'),
 (20, 'Giovana Martins', 'giovana.martins@gmail.com', 'carga146'),
 (21, 'Henrique Dias', 'henrique.dias@gmail.com', 'carga147'),
 (22, 'Isabela Ramos', 'isabela.ramos@gmail.com', 'carga148'),
 (23, 'João Mendes', 'joao.mendes@gmail.com', 'carga149');

INSERT INTO Telefone (telefone, codigo_usuario) VALUES
 ('83999990101', 14), ('83999990102', 15), ('83999990103', 16),
 ('83999990104', 17), ('83999990105', 18), ('83999990106', 19),
 ('83999990107', 20), ('83999990108', 21), ('83999990109', 22),
 ('83999990110', 23);

INSERT INTO Competicao (codigo_competicao, nome_competicao, limite_registro_retroativo, data_inicio, data_fim, regras_penalidade, codigo_usuario) VALUES
 (6, 'Maratona de Corrida', 5, '2026-06-01', '2026-06-30', 3, 14),
 (7, 'Organização da Casa', 7, '2026-07-01', '2026-07-31', 2, 16),
 (8, 'Desafio da Meditação', 4, '2026-08-01', '2026-08-31', 4, 18);

INSERT INTO Participacao (codigo_usuario, codigo_competicao, status_de_participacao, data_entrada) VALUES
 (14, 6, TRUE, '2026-06-01'), (15, 6, TRUE, '2026-06-02'), (16, 6, TRUE, '2026-06-03'),
 (17, 6, FALSE, '2026-06-04'), (18, 6, TRUE, '2026-06-05'),
 (16, 7, TRUE, '2026-07-01'), (17, 7, TRUE, '2026-07-02'), (18, 7, TRUE, '2026-07-03'),
 (19, 7, TRUE, '2026-07-04'), (20, 7, FALSE, '2026-07-05'),
 (18, 8, TRUE, '2026-08-01'), (19, 8, TRUE, '2026-08-02'), (20, 8, TRUE, '2026-08-03'),
 (21, 8, TRUE, '2026-08-04'), (22, 8, TRUE, '2026-08-05');

INSERT INTO Notificacao (codigo_notificacao, descricao_notificacao, codigo_competicao) VALUES
 (13, 'A maratona começa segunda-feira.', 6), (14, 'Registre sua distância do dia.', 6),
 (15, 'Organize um cômodo hoje.', 7), (16, 'Você está na metade do desafio.', 7),
 (17, 'Reserve cinco minutos para respirar.', 8), (18, 'Mantenha a sequência de meditação.', 8);

INSERT INTO Recebimento (codigo_notificacao, codigo_usuario, data_criacao) VALUES
 (13, 14, '2026-05-30'), (13, 15, '2026-05-30'), (13, 16, '2026-05-30'),
 (14, 14, '2026-06-10'), (14, 15, '2026-06-10'), (14, 16, '2026-06-10'),
 (15, 16, '2026-07-01'), (15, 17, '2026-07-02'), (15, 18, '2026-07-03'), (15, 19, '2026-07-04'),
 (16, 16, '2026-07-15'), (16, 17, '2026-07-15'), (16, 18, '2026-07-15'), (16, 19, '2026-07-15'),
 (17, 18, '2026-08-01'), (17, 19, '2026-08-02'), (17, 20, '2026-08-03'),
 (18, 18, '2026-08-15'), (18, 19, '2026-08-15'), (18, 20, '2026-08-15');

INSERT INTO Habito (codigo_habito, nome_habito, descricao_habito, codigo_competicao) VALUES
 (16, 'Correr cinco quilômetros', 'Completar uma corrida de cinco quilômetros.', 6),
 (17, 'Alongar antes da corrida', 'Fazer alongamento por dez minutos.', 6),
 (18, 'Registrar o percurso', 'Anotar a distância e o tempo do percurso.', 6),
 (19, 'Arrumar a cozinha', 'Deixar pia, bancada e armários organizados.', 7),
 (20, 'Organizar o quarto', 'Guardar objetos e manter o quarto limpo.', 7),
 (21, 'Separar recicláveis', 'Separar corretamente os materiais recicláveis.', 7),
 (22, 'Meditar dez minutos', 'Praticar meditação guiada ou silenciosa.', 8),
 (23, 'Respiração consciente', 'Realizar uma sequência de respiração consciente.', 8),
 (24, 'Anotar aprendizados', 'Registrar uma reflexão após a prática.', 8),
 (25, 'Caminhar ao ar livre', 'Fazer uma caminhada leve em contato com a natureza.', 6),
 (26, 'Planejar a semana', 'Definir os dias e horários dos treinos.', 6),
 (27, 'Doar itens sem uso', 'Separar itens em bom estado para doação.', 7),
 (28, 'Limpar a mesa de trabalho', 'Organizar a superfície e os materiais de trabalho.', 7),
 (29, 'Desligar notificações', 'Praticar sem interrupções do celular.', 8),
 (30, 'Fazer escaneamento corporal', 'Observar conscientemente as sensações do corpo.', 8);

INSERT INTO Leitura (codigo_habito, nome_livro, horas_lidas) VALUES
 (16, 'Nascido para correr', 2.5), (19, 'A mágica da arrumação', 1.5), (22, 'Atenção plena', 3.0);

INSERT INTO Categoria_exercicio (codigo_categoria, nome_categoria, descricao_categoria) VALUES
 (5, 'Corrida', 'Exercícios de corrida e resistência.'),
 (6, 'Mobilidade', 'Exercícios de mobilidade e preparação.'),
 (7, 'Respiração', 'Práticas de respiração e relaxamento.'),
 (8, 'Caminhada', 'Atividades de caminhada ao ar livre.');

INSERT INTO Exercicio (codigo_habito, horas_exercitadas) VALUES
 (16, 1.0), (17, 0.2), (18, 0.1), (25, 0.8), (26, 0.3), (22, 0.2), (23, 0.2), (29, 0.1), (30, 0.2);

INSERT INTO Classificacao_exercicio (codigo_habito, codigo_categoria) VALUES
 (16, 5), (17, 6), (18, 5), (25, 8), (26, 6), (22, 7), (23, 7), (29, 7), (30, 7);

INSERT INTO Controle_diario (codigo_controle_diario, data, status, registro_retroativo, descricao_comprovacao, imagem_comprovacao, qtd_habitos_cumpridos, pontos_participante, codigo_usuario, codigo_competicao) VALUES
 (15, '2026-06-06', TRUE, FALSE, 'Corrida completa com percurso registrado.', 'comprovantes/corrida_aline.jpg', 3, 30, 14, 6),
 (16, '2026-06-07', TRUE, FALSE, 'Alongamento e corrida realizados.', NULL, 2, 20, 15, 6),
 (17, '2026-06-08', TRUE, TRUE, 'Registro feito após o treino.', NULL, 1, 10, 16, 6),
 (18, '2026-07-06', TRUE, FALSE, 'Cozinha e quarto organizados.', 'comprovantes/casa_camila.jpg', 2, 20, 16, 7),
 (19, '2026-07-07', TRUE, FALSE, 'Itens separados para doação.', NULL, 1, 10, 17, 7),
 (20, '2026-07-08', FALSE, TRUE, 'Dia corrido, nenhuma tarefa concluída.', NULL, 0, 0, 18, 7),
 (21, '2026-08-06', TRUE, FALSE, 'Meditação e respiração realizadas.', NULL, 2, 20, 18, 8),
 (22, '2026-08-07', TRUE, FALSE, 'Prática silenciosa pela manhã.', NULL, 1, 10, 19, 8),
 (23, '2026-08-08', TRUE, TRUE, 'Reflexão registrada no fim do dia.', 'comprovantes/meditacao_giovana.jpg', 2, 20, 20, 8),
 (24, '2026-08-09', TRUE, TRUE, 'Caminhada e respiração concluídas.', NULL, 2, 20, 21, 8);

INSERT INTO Execucao_habito (codigo_habito, codigo_controle_diario, habito_foi_realizado) VALUES
 (16, 15, TRUE), (17, 15, TRUE), (18, 15, TRUE), (25, 15, FALSE),
 (16, 16, TRUE), (17, 16, TRUE), (18, 16, FALSE), (25, 16, FALSE),
 (16, 17, TRUE), (17, 17, FALSE), (18, 17, FALSE), (25, 17, FALSE),
 (19, 18, TRUE), (20, 18, TRUE), (21, 18, FALSE), (27, 18, FALSE), (28, 18, FALSE),
 (19, 19, FALSE), (20, 19, FALSE), (21, 19, TRUE), (27, 19, FALSE), (28, 19, FALSE),
 (19, 20, FALSE), (20, 20, FALSE), (21, 20, FALSE), (27, 20, FALSE), (28, 20, FALSE),
 (22, 21, TRUE), (23, 21, TRUE), (24, 21, FALSE), (29, 21, FALSE), (30, 21, FALSE),
 (22, 22, TRUE), (23, 22, FALSE), (24, 22, FALSE), (29, 22, FALSE), (30, 22, FALSE),
 (22, 23, TRUE), (23, 23, FALSE), (24, 23, TRUE), (29, 23, FALSE), (30, 23, FALSE),
 (22, 24, FALSE), (23, 24, TRUE), (24, 24, TRUE), (29, 24, FALSE), (30, 24, FALSE);

INSERT INTO Justificativa (descricao_justificativa, codigo_controle_diario) VALUES
 ('Chuva forte durante o treino', 17), ('Reunião prolongada', 20), ('Falta de tempo no fim do dia', 22);

INSERT INTO Falha (qtd_habitos_nao_realizados, pontos_perdidos, codigo_controle_diario, data_falha) VALUES
 (1, 10, 16, '2026-06-07'), (3, 30, 17, '2026-06-08'),
 (3, 30, 19, '2026-07-07'), (5, 50, 20, '2026-07-08'),
 (3, 30, 22, '2026-08-07');

INSERT INTO Penalidade (codigo_penalidade, nome_penalidade, descricao_penalidade) VALUES
 (4, 'Restrição temporária', 'Reduz a participação em uma atividade do grupo.'),
 (5, 'Meta adicional', 'Inclui uma meta extra no próximo dia.'),
 (6, 'Alerta ao responsável', 'Informa o responsável sobre a sequência de falhas.');

INSERT INTO Sancao (codigo_penalidade, codigo_falha) VALUES
 (4, 11), (5, 12), (4, 13), (6, 14), (5, 15);

-- Mantém os próximos valores das colunas SERIAL acima dos códigos explícitos.
SELECT setval(pg_get_serial_sequence('usuario', 'codigo_usuario'), 23);
SELECT setval(pg_get_serial_sequence('telefone', 'codigo_telefone'), 11);
SELECT setval(pg_get_serial_sequence('competicao', 'codigo_competicao'), 8);
SELECT setval(pg_get_serial_sequence('habito', 'codigo_habito'), 30);
SELECT setval(pg_get_serial_sequence('notificacao', 'codigo_notificacao'), 18);
SELECT setval(pg_get_serial_sequence('controle_diario', 'codigo_controle_diario'), 24);
SELECT setval(pg_get_serial_sequence('categoria_exercicio', 'codigo_categoria'), 8);
SELECT setval(pg_get_serial_sequence('justificativa', 'codigo_justificativa'), 6);
SELECT setval(pg_get_serial_sequence('falha', 'codigo_falha'), 15);
SELECT setval(pg_get_serial_sequence('penalidade', 'codigo_penalidade'), 6);
