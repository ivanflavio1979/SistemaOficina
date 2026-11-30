-- ============================================================
-- SISTEMA DE OFICINA MECÂNICA - SQL SERVER
-- Tabelas: Cliente, Mecânico, Serviços, Ordem de Serviço
-- ============================================================

-- Criar o banco de dados
CREATE DATABASE OficinaMecanica;
GO

USE OficinaMecanica;
GO

-- ============================================================
-- TABELA: CLIENTE
-- Armazena os dados dos clientes da oficina
-- ============================================================
CREATE TABLE Cliente (
    ClienteId       INT IDENTITY(1,1) NOT NULL,
    Nome            VARCHAR(100)      NOT NULL,
    CPF             VARCHAR(14)       NOT NULL,
    RG              VARCHAR(12)       NULL,
    DataNascimento  DATE              NULL,
    Sexo            CHAR(1)           NULL,
    Telefone        VARCHAR(15)       NOT NULL,
    Celular         VARCHAR(15)       NULL,
    Email           VARCHAR(100)      NULL,
    Logradouro      VARCHAR(150)      NULL,
    Numero          VARCHAR(10)       NULL,
    Complemento     VARCHAR(50)       NULL,
    Bairro          VARCHAR(100)      NULL,
    Cidade          VARCHAR(100)      NULL,
    Estado          CHAR(2)           NULL,
    CEP             VARCHAR(9)        NULL,
    DataCadastro    DATETIME          NOT NULL DEFAULT GETDATE(),
    Ativo           BIT               NOT NULL DEFAULT 1,
    
    CONSTRAINT PK_Cliente PRIMARY KEY (ClienteId),
    CONSTRAINT UQ_Cliente_CPF UNIQUE (CPF),
    CONSTRAINT CK_Cliente_Sexo CHECK (Sexo IN ('M', 'F', 'N'))
);
GO

-- ============================================================
-- TABELA: MECANICO
-- Armazena os dados dos mecânicos da oficina
-- ============================================================
CREATE TABLE Mecanico (
    MecanicoId      INT IDENTITY(1,1) NOT NULL,
    Nome            VARCHAR(100)      NOT NULL,
    CPF             VARCHAR(14)       NOT NULL,
    RG              VARCHAR(12)       NULL,
    DataNascimento  DATE              NULL,
    Telefone        VARCHAR(15)       NULL,
    Celular         VARCHAR(15)       NOT NULL,
    Email           VARCHAR(100)      NULL,
    Especialidade   VARCHAR(100)      NULL,
    DataAdmissao    DATE              NOT NULL,
    DataDemissao    DATE              NULL,
    Salario         DECIMAL(10,2)     NULL,
    Ativo           BIT               NOT NULL DEFAULT 1,
    
    CONSTRAINT PK_Mecanico PRIMARY KEY (MecanicoId),
    CONSTRAINT UQ_Mecanico_CPF UNIQUE (CPF)
);
GO

-- ============================================================
-- TABELA: VEICULO
-- Armazena os veículos dos clientes
-- ============================================================
CREATE TABLE Veiculo (
    VeiculoId       INT IDENTITY(1,1) NOT NULL,
    ClienteId       INT               NOT NULL,
    Placa           VARCHAR(8)        NOT NULL,
    Marca           VARCHAR(50)       NOT NULL,
    Modelo          VARCHAR(50)       NOT NULL,
    AnoFabricacao   INT               NULL,
    AnoModelo       INT               NULL,
    Cor             VARCHAR(30)       NULL,
    Kilometragem    INT               NULL,
    Renavam         VARCHAR(20)       NULL,
    TipoCombustivel VARCHAR(20)       NULL,
    
    CONSTRAINT PK_Veiculo PRIMARY KEY (VeiculoId),
    CONSTRAINT FK_Veiculo_Cliente FOREIGN KEY (ClienteId) REFERENCES Cliente(ClienteId),
    CONSTRAINT UQ_Veiculo_Placa UNIQUE (Placa)
);
GO

-- ============================================================
-- TABELA: SERVICO
-- Catálogo de serviços oferecidos pela oficina
-- ============================================================
CREATE TABLE Servico (
    ServicoId       INT IDENTITY(1,1) NOT NULL,
    Descricao       VARCHAR(200)      NOT NULL,
    Categoria       VARCHAR(50)       NOT NULL,
    ValorMaoDeObra  DECIMAL(10,2)     NOT NULL DEFAULT 0,
    TempoEstimado   INT               NULL,  -- Tempo em minutos
    Ativo           BIT               NOT NULL DEFAULT 1,
    
    CONSTRAINT PK_Servico PRIMARY KEY (ServicoId),
    CONSTRAINT CK_Servico_ValorMaoDeObra CHECK (ValorMaoDeObra >= 0),
    CONSTRAINT CK_Servico_TempoEstimado CHECK (TempoEstimado > 0)
);
GO

-- ============================================================
-- TABELA: ORDEM_SERVICO
-- Registra as ordens de serviço
-- ============================================================
CREATE TABLE OrdemServico (
    OrdemServicoId      INT IDENTITY(1,1) NOT NULL,
    NumeroOS            VARCHAR(20)       NOT NULL,
    ClienteId           INT               NOT NULL,
    VeiculoId           INT               NOT NULL,
    MecanicoId          INT               NOT NULL,
    DataEntrada         DATETIME          NOT NULL DEFAULT GETDATE(),
    DataPrevisao        DATETIME          NULL,
    DataSaida           DATETIME          NULL,
    DescricaoProblema   VARCHAR(500)      NOT NULL,
    Diagnostico         VARCHAR(500)      NULL,
    Observacoes         VARCHAR(500)      NULL,
    Status              VARCHAR(20)       NOT NULL DEFAULT 'Aberta',
    ValorTotal          DECIMAL(10,2)     NOT NULL DEFAULT 0,
    FormaPagamento      VARCHAR(30)       NULL,
    
    CONSTRAINT PK_OrdemServico PRIMARY KEY (OrdemServicoId),
    CONSTRAINT FK_OS_Cliente FOREIGN KEY (ClienteId) REFERENCES Cliente(ClienteId),
    CONSTRAINT FK_OS_Veiculo FOREIGN KEY (VeiculoId) REFERENCES Veiculo(VeiculoId),
    CONSTRAINT FK_OS_Mecanico FOREIGN KEY (MecanicoId) REFERENCES Mecanico(MecanicoId),
    CONSTRAINT UQ_OS_Numero UNIQUE (NumeroOS),
    CONSTRAINT CK_OS_Status CHECK (Status IN ('Aberta', 'Em Andamento', 'Aguardando Pecas', 'Concluida', 'Cancelada', 'Entregue')),
    CONSTRAINT CK_OS_ValorTotal CHECK (ValorTotal >= 0)
);
GO

-- ============================================================
-- TABELA: ITEM_ORDEM_SERVICO
-- Itens (serviços e peças) de cada ordem de serviço
-- ============================================================
CREATE TABLE ItemOrdemServico (
    ItemOSId        INT IDENTITY(1,1) NOT NULL,
    OrdemServicoId  INT               NOT NULL,
    ServicoId       INT               NOT NULL,
    Quantidade      INT               NOT NULL DEFAULT 1,
    ValorUnitario   DECIMAL(10,2)     NOT NULL,
    ValorTotal      DECIMAL(10,2)     NOT NULL,
    Observacao      VARCHAR(200)      NULL,
    
    CONSTRAINT PK_ItemOrdemServico PRIMARY KEY (ItemOSId),
    CONSTRAINT FK_ItemOS_OrdemServico FOREIGN KEY (OrdemServicoId) REFERENCES OrdemServico(OrdemServicoId),
    CONSTRAINT FK_ItemOS_Servico FOREIGN KEY (ServicoId) REFERENCES Servico(ServicoId),
    CONSTRAINT CK_ItemOS_Quantidade CHECK (Quantidade > 0),
    CONSTRAINT CK_ItemOS_ValorUnitario CHECK (ValorUnitario >= 0),
    CONSTRAINT CK_ItemOS_ValorTotal CHECK (ValorTotal >= 0)
);
GO

-- ============================================================
-- TABELA: PECA
-- Catálogo de peças utilizadas nos serviços
-- ============================================================
CREATE TABLE Peca (
    PecaId          INT IDENTITY(1,1) NOT NULL,
    Descricao       VARCHAR(200)      NOT NULL,
    CodigoFabricante VARCHAR(50)      NULL,
    Categoria       VARCHAR(50)       NULL,
    ValorUnitario   DECIMAL(10,2)     NOT NULL DEFAULT 0,
    EstoqueMinimo   INT               NOT NULL DEFAULT 0,
    EstoqueAtual    INT               NOT NULL DEFAULT 0,
    Ativo           BIT               NOT NULL DEFAULT 1,
    
    CONSTRAINT PK_Peca PRIMARY KEY (PecaId),
    CONSTRAINT CK_Peca_ValorUnitario CHECK (ValorUnitario >= 0),
    CONSTRAINT CK_Peca_EstoqueMinimo CHECK (EstoqueMinimo >= 0),
    CONSTRAINT CK_Peca_EstoqueAtual CHECK (EstoqueAtual >= 0)
);
GO

-- ============================================================
-- TABELA: ITEM_PECA
-- Peças utilizadas em cada ordem de serviço
-- ============================================================
CREATE TABLE ItemPeca (
    ItemPecaId      INT IDENTITY(1,1) NOT NULL,
    OrdemServicoId  INT               NOT NULL,
    PecaId          INT               NOT NULL,
    Quantidade      INT               NOT NULL DEFAULT 1,
    ValorUnitario   DECIMAL(10,2)     NOT NULL,
    ValorTotal      DECIMAL(10,2)     NOT NULL,
    
    CONSTRAINT PK_ItemPeca PRIMARY KEY (ItemPecaId),
    CONSTRAINT FK_ItemPeca_OrdemServico FOREIGN KEY (OrdemServicoId) REFERENCES OrdemServico(OrdemServicoId),
    CONSTRAINT FK_ItemPeca_Peca FOREIGN KEY (PecaId) REFERENCES Peca(PecaId),
    CONSTRAINT CK_ItemPeca_Quantidade CHECK (Quantidade > 0),
    CONSTRAINT CK_ItemPeca_ValorUnitario CHECK (ValorUnitario >= 0),
    CONSTRAINT CK_ItemPeca_ValorTotal CHECK (ValorTotal >= 0)
);
GO

-- ============================================================
-- ÍNDICES PARA MELHOR PERFORMANCE
-- ============================================================
CREATE INDEX IX_Cliente_Nome ON Cliente(Nome);
CREATE INDEX IX_Cliente_Telefone ON Cliente(Telefone);
CREATE INDEX IX_Mecanico_Nome ON Mecanico(Nome);
CREATE INDEX IX_Veiculo_ClienteId ON Veiculo(ClienteId);
CREATE INDEX IX_Veiculo_Placa ON Veiculo(Placa);
CREATE INDEX IX_OS_ClienteId ON OrdemServico(ClienteId);
CREATE INDEX IX_OS_MecanicoId ON OrdemServico(MecanicoId);
CREATE INDEX IX_OS_Status ON OrdemServico(Status);
CREATE INDEX IX_OS_DataEntrada ON OrdemServico(DataEntrada);
CREATE INDEX IX_ItemOS_OrdemServicoId ON ItemOrdemServico(OrdemServicoId);
CREATE INDEX IX_ItemPeca_OrdemServicoId ON ItemPeca(OrdemServicoId);
GO

-- ============================================================
-- DADOS DE EXEMPLO - CLIENTES
-- ============================================================
INSERT INTO Cliente (Nome, CPF, RG, DataNascimento, Sexo, Telefone, Celular, Email, Logradouro, Numero, Complemento, Bairro, Cidade, Estado, CEP)
VALUES
('João da Silva', '123.456.789-00', '12.345.678-9', '1985-03-15', 'M', '(11) 3456-7890', '(11) 98765-4321', 'joao.silva@email.com', 'Rua das Flores', '123', 'Apto 45', 'Centro', 'São Paulo', 'SP', '01001-000'),
('Maria Oliveira', '987.654.321-00', '98.765.432-1', '1990-07-22', 'F', '(11) 2345-6789', '(11) 91234-5678', 'maria.oliveira@email.com', 'Av. Brasil', '456', NULL, 'Jardim América', 'São Paulo', 'SP', '01400-000'),
('Carlos Santos', '456.789.123-00', '45.678.912-3', '1978-11-08', 'M', '(11) 4567-8901', '(11) 99876-5432', 'carlos.santos@email.com', 'Rua Augusta', '789', 'Casa 2', 'Consolação', 'São Paulo', 'SP', '01304-000'),
('Ana Pereira', '321.654.987-00', '32.165.498-7', '1995-01-30', 'F', '(11) 5678-9012', '(11) 98888-7777', 'ana.pereira@email.com', 'Rua Oscar Freire', '1000', NULL, 'Pinheiros', 'São Paulo', 'SP', '01426-001'),
('Roberto Lima', '654.321.987-00', '65.432.198-7', '1982-09-12', 'M', '(11) 6789-0123', '(11) 97777-6666', 'roberto.lima@email.com', 'Rua Pamplona', '500', 'Bloco B', 'Jardim Paulista', 'São Paulo', 'SP', '01405-001');
GO

-- ============================================================
-- DADOS DE EXEMPLO - MECÂNICOS
-- ============================================================
INSERT INTO Mecanico (Nome, CPF, RG, DataNascimento, Telefone, Celular, Email, Especialidade, DataAdmissao, Salario)
VALUES
('Pedro Mecânico', '111.222.333-44', '11.222.333-4', '1980-05-20', '(11) 3333-4444', '(11) 96666-5555', 'pedro@oficina.com', 'Motor e Câmbio', '2015-01-10', 3500.00),
('Lucas Ferreira', '222.333.444-55', '22.333.444-5', '1988-08-14', '(11) 4444-5555', '(11) 95555-4444', 'lucas@oficina.com', 'Elétrica e Eletrônica', '2017-03-20', 3200.00),
('André Souza', '333.444.555-66', '33.444.555-6', '1992-12-03', '(11) 5555-6666', '(11) 94444-3333', 'andre@oficina.com', 'Suspensão e Freios', '2019-06-15', 2800.00),
('Marcos Oliveira', '444.555.666-77', '44.555.666-7', '1985-04-25', '(11) 6666-7777', '(11) 93333-2222', 'marcos@oficina.com', 'Injeção Eletrônica', '2016-09-01', 3400.00);
GO

-- ============================================================
-- DADOS DE EXEMPLO - VEÍCULOS
-- ============================================================
INSERT INTO Veiculo (ClienteId, Placa, Marca, Modelo, AnoFabricacao, AnoModelo, Cor, Kilometragem, Renavam, TipoCombustivel)
VALUES
(1, 'ABC-1D23', 'Volkswagen', 'Gol', 2018, 2019, 'Prata', 45000, '12345678901', 'Flex'),
(2, 'DEF-4G56', 'Fiat', 'Argo', 2020, 2020, 'Branco', 28000, '23456789012', 'Flex'),
(3, 'GHI-7J89', 'Chevrolet', 'Onix', 2019, 2019, 'Preto', 52000, '34567890123', 'Flex'),
(1, 'JKL-0K12', 'Toyota', 'Corolla', 2021, 2022, 'Prata', 15000, '45678901234', 'Híbrido'),
(4, 'MNO-3L45', 'Hyundai', 'HB20', 2017, 2018, 'Vermelho', 68000, '56789012345', 'Flex'),
(5, 'PQR-6M78', 'Ford', 'Ka', 2016, 2017, 'Azul', 85000, '67890123456', 'Flex');
GO

-- ============================================================
-- DADOS DE EXEMPLO - SERVIÇOS
-- ============================================================
INSERT INTO Servico (Descricao, Categoria, ValorMaoDeObra, TempoEstimado)
VALUES
('Troca de Óleo do Motor', 'Manutenção Preventiva', 80.00, 30),
('Troca de Filtro de Óleo', 'Manutenção Preventiva', 40.00, 20),
('Troca de Filtro de Ar', 'Manutenção Preventiva', 35.00, 15),
('Alinhamento e Balanceamento', 'Suspensão e Direção', 120.00, 60),
('Troca de Pastilhas de Freio', 'Freios', 150.00, 90),
('Troca de Disco de Freio', 'Freios', 200.00, 120),
('Troca de Amortecedor', 'Suspensão e Direção', 250.00, 180),
('Revisão Completa', 'Manutenção Preventiva', 350.00, 240),
('Troca de Correia Dentada', 'Motor', 300.00, 180),
('Troca de Velas de Ignição', 'Motor', 100.00, 45),
('Diagnóstico Eletrônico', 'Elétrica', 150.00, 60),
('Troca de Bateria', 'Elétrica', 50.00, 20),
('Troca de Embreagem', 'Câmbio', 500.00, 360),
('Retífica de Motor', 'Motor', 1500.00, 480),
('Troca de Radiador', 'Arrefecimento', 200.00, 120),
('Higienização do Ar Condicionado', 'Ar Condicionado', 180.00, 90),
('Troca de Correia do Alternador', 'Motor', 120.00, 60),
('Limpeza de Bico Injetor', 'Motor', 200.00, 90),
('Troca de Pneus', 'Pneus', 60.00, 40),
('Cristalização de Faróis', 'Estética', 100.00, 60);
GO

-- ============================================================
-- DADOS DE EXEMPLO - PEÇAS
-- ============================================================
INSERT INTO Peca (Descricao, CodigoFabricante, Categoria, ValorUnitario, EstoqueMinimo, EstoqueAtual)
VALUES
('Óleo Motor 5W30 Sintético 1L', 'OIL5W30-1L', 'Lubrificantes', 45.90, 20, 50),
('Filtro de Óleo - Gol 1.0', 'FILT-OL-GOL10', 'Filtros', 25.00, 10, 30),
('Filtro de Ar - Gol 1.0', 'FILT-AR-GOL10', 'Filtros', 35.00, 10, 25),
('Pastilha de Freio Dianteira - Universal', 'PAST-FR-UNIV', 'Freios', 89.90, 5, 15),
('Disco de Freio - Gol/Voyage', 'DISC-FR-GOL', 'Freios', 120.00, 4, 10),
('Amortecedor Dianteiro - Gol', 'AMOR-DI-GOL', 'Suspensão', 280.00, 4, 8),
('Vela de Ignição NGK', 'VELA-NGK-BKR6E', 'Motor', 22.00, 20, 60),
('Correia Dentada - Gol 1.0', 'CORR-DT-GOL10', 'Motor', 75.00, 5, 12),
('Bateria 60Ah Moura', 'BAT-MOURA-60AH', 'Elétrica', 450.00, 3, 8),
('Radiador - Gol 1.0', 'RAD-GOL-10', 'Arrefecimento', 320.00, 2, 5),
('Kit Embreagem - Gol 1.0', 'KIT-EMB-GOL10', 'Câmbio', 650.00, 2, 4),
('Bomba d''Água - Gol 1.0', 'BOMB-AGUA-GOL', 'Arrefecimento', 180.00, 3, 7),
('Termostato - Universal', 'TERM-UNIV', 'Arrefecimento', 65.00, 5, 12),
('Pneu 175/70 R14', 'PNEU-175-70R14', 'Pneus', 320.00, 8, 20),
('Filtro de Cabine - Gol', 'FILT-CAB-GOL', 'Filtros', 40.00, 10, 22);
GO

-- ============================================================
-- DADOS DE EXEMPLO - ORDENS DE SERVIÇO
-- ============================================================
INSERT INTO OrdemServico (NumeroOS, ClienteId, VeiculoId, MecanicoId, DataEntrada, DataPrevisao, DataSaida, DescricaoProblema, Diagnostico, Observacoes, Status, ValorTotal, FormaPagamento)
VALUES
('OS-2024-0001', 1, 1, 1, '2024-01-15 08:00', '2024-01-15 14:00', '2024-01-15 13:30', 'Barulho no freio dianteiro', 'Pastilhas de freio desgastadas', 'Cliente orientado sobre troca preventiva dos discos', 'Entregue', 389.80, 'Cartão de Crédito'),
('OS-2024-0002', 2, 2, 2, '2024-01-16 09:00', '2024-01-17 18:00', '2024-01-17 16:00', 'Carro falhando e luz da injeção acesa', 'Velas de ignição gastas e bico injetor sujo', 'Recomendado troca de filtro de combustível na próxima', 'Entregue', 412.00, 'PIX'),
('OS-2024-0003', 3, 3, 3, '2024-01-18 07:30', '2024-01-19 18:00', NULL, 'Carro puxando para a direita', 'Amortecedor dianteiro direito com vazamento', 'Aguardando autorização do cliente para prosseguir', 'Aguardando Pecas', 280.00, NULL),
('OS-2024-0004', 1, 4, 4, '2024-01-20 10:00', '2024-01-22 18:00', NULL, 'Revisão dos 15.000 km', 'Revisão preventiva conforme fabricante', 'Veículo Toyota Corolla 2022', 'Em Andamento', 0, NULL),
('OS-2024-0005', 4, 5, 1, '2024-01-22 08:00', '2024-01-23 18:00', '2024-01-23 15:00', 'Ar condicionado sem gelar', 'Falta de gás e filtro de cabine entupido', 'Sistema recarregado e filtro substituído', 'Entregue', 350.00, 'Dinheiro');
GO

-- ============================================================
-- DADOS DE EXEMPLO - ITENS DA ORDEM DE SERVIÇO
-- ============================================================
-- OS-2024-0001: Troca de pastilhas de freio
INSERT INTO ItemOrdemServico (OrdemServicoId, ServicoId, Quantidade, ValorUnitario, ValorTotal, Observacao)
VALUES
(1, 5, 1, 150.00, 150.00, 'Troca das pastilhas dianteiras'),
(1, 5, 1, 200.00, 200.00, NULL); -- Troca de disco (valor da peça incluso no serviço)

-- OS-2024-0002: Velas e limpeza de bico
INSERT INTO ItemOrdemServico (OrdemServicoId, ServicoId, Quantidade, ValorUnitario, ValorTotal, Observacao)
VALUES
(2, 10, 1, 100.00, 100.00, 'Troca de 4 velas'),
(2, 18, 1, 200.00, 200.00, 'Limpeza ultrassônica dos 4 bicos');

-- OS-2024-0005: Ar condicionado
INSERT INTO ItemOrdemServico (OrdemServicoId, ServicoId, Quantidade, ValorUnitario, ValorTotal, Observacao)
VALUES
(5, 16, 1, 180.00, 180.00, 'Higienização completa do sistema');

-- ============================================================
-- DADOS DE EXEMPLO - ITENS DE PEÇAS NAS ORDENS
-- ============================================================
-- OS-2024-0001: Peças usadas
INSERT INTO ItemPeca (OrdemServicoId, PecaId, Quantidade, ValorUnitario, ValorTotal)
VALUES
(1, 4, 1, 89.90, 89.90);  -- Pastilha de freio

-- OS-2024-0002: Peças usadas
INSERT INTO ItemPeca (OrdemServicoId, PecaId, Quantidade, ValorUnitario, ValorTotal)
VALUES
(2, 7, 4, 22.00, 88.00),   -- 4 Velas de ignição
(2, 15, 1, 40.00, 40.00);  -- Filtro de cabine (bonus)

-- OS-2024-0005: Peças usadas
INSERT INTO ItemPeca (OrdemServicoId, PecaId, Quantidade, ValorUnitario, ValorTotal)
VALUES
(5, 15, 1, 40.00, 40.00);  -- Filtro de cabine

-- ============================================================
-- VIEWS ÚTEIS PARA CONSULTAS FREQUENTES
-- ============================================================

-- View: Ordens de Serviço com detalhes completos
CREATE VIEW vw_OrdemServicoCompleta AS
SELECT 
    OS.OrdemServicoId,
    OS.NumeroOS,
    OS.DataEntrada,
    OS.DataPrevisao,
    OS.DataSaida,
    OS.Status,
    OS.DescricaoProblema,
    OS.Diagnostico,
    OS.Observacoes,
    OS.ValorTotal,
    OS.FormaPagamento,
    C.Nome AS ClienteNome,
    C.Telefone AS ClienteTelefone,
    C.Celular AS ClienteCelular,
    V.Placa,
    V.Marca,
    V.Modelo,
    V.AnoFabricacao,
    V.AnoModelo,
    V.Cor,
    V.Kilometragem,
    M.Nome AS MecanicoNome,
    M.Especialidade AS MecanicoEspecialidade
FROM OrdemServico OS
INNER JOIN Cliente C ON OS.ClienteId = C.ClienteId
INNER JOIN Veiculo V ON OS.VeiculoId = V.VeiculoId
INNER JOIN Mecanico M ON OS.MecanicoId = M.MecanicoId;
GO

-- View: Resumo financeiro por mecânico
CREATE VIEW vw_ResumoFinanceiroMecanico AS
SELECT 
    M.MecanicoId,
    M.Nome AS MecanicoNome,
    COUNT(DISTINCT OS.OrdemServicoId) AS TotalOS,
    SUM(CASE WHEN OS.Status = 'Entregue' THEN OS.ValorTotal ELSE 0 END) AS ValorTotalEntregue,
    SUM(CASE WHEN OS.Status = 'Em Andamento' THEN 1 ELSE 0 END) AS OSEmAndamento,
    SUM(CASE WHEN OS.Status = 'Aguardando Pecas' THEN 1 ELSE 0 END) AS OSAguardandoPecas
FROM Mecanico M
LEFT JOIN OrdemServico OS ON M.MecanicoId = OS.MecanicoId
GROUP BY M.MecanicoId, M.Nome;
GO

-- View: Histórico de serviços por veículo
CREATE VIEW vw_HistoricoVeiculo AS
SELECT 
    V.VeiculoId,
    V.Placa,
    V.Marca + ' ' + V.Modelo AS Veiculo,
    C.Nome AS Proprietario,
    OS.NumeroOS,
    OS.DataEntrada,
    OS.DescricaoProblema,
    OS.Diagnostico,
    OS.Status,
    OS.ValorTotal
FROM Veiculo V
INNER JOIN Cliente C ON V.ClienteId = C.ClienteId
INNER JOIN OrdemServico OS ON V.VeiculoId = OS.VeiculoId;
GO

-- ============================================================
-- STORED PROCEDURES ÚTEIS
-- ============================================================

-- Procedure: Criar nova Ordem de Serviço
CREATE PROCEDURE sp_CriarOrdemServico
    @ClienteId          INT,
    @VeiculoId          INT,
    @MecanicoId         INT,
    @DescricaoProblema  VARCHAR(500),
    @DataPrevisao       DATETIME = NULL,
    @Observacoes        VARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @NumeroOS VARCHAR(20);
    DECLARE @Ano VARCHAR(4) = CAST(YEAR(GETDATE()) AS VARCHAR(4));
    DECLARE @ProximoNumero INT;
    
    -- Gerar próximo número da OS
    SELECT @ProximoNumero = ISNULL(MAX(CAST(RIGHT(NumeroOS, 4) AS INT)), 0) + 1
    FROM OrdemServico
    WHERE NumeroOS LIKE 'OS-' + @Ano + '-%';
    
    SET @NumeroOS = 'OS-' + @Ano + '-' + RIGHT('0000' + CAST(@ProximoNumero AS VARCHAR(4)), 4);
    
    INSERT INTO OrdemServico (NumeroOS, ClienteId, VeiculoId, MecanicoId, DataEntrada, DataPrevisao, DescricaoProblema, Observacoes, Status)
    VALUES (@NumeroOS, @ClienteId, @VeiculoId, @MecanicoId, GETDATE(), @DataPrevisao, @DescricaoProblema, @Observacoes, 'Aberta');
    
    SELECT @NumeroOS AS NumeroOSGerado, SCOPE_IDENTITY() AS OrdemServicoId;
END
GO

-- Procedure: Atualizar status da OS
CREATE PROCEDURE sp_AtualizarStatusOS
    @OrdemServicoId INT,
    @NovoStatus     VARCHAR(20),
    @Diagnostico    VARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    UPDATE OrdemServico
    SET Status = @NovoStatus,
        Diagnostico = ISNULL(@Diagnostico, Diagnostico),
        DataSaida = CASE WHEN @NovoStatus = 'Entregue' THEN GETDATE() ELSE DataSaida END
    WHERE OrdemServicoId = @OrdemServicoId;
    
    IF @@ROWCOUNT = 0
        RAISERROR('Ordem de serviço não encontrada.', 16, 1);
END
GO

-- Procedure: Calcular total da OS
CREATE PROCEDURE sp_CalcularTotalOS
    @OrdemServicoId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @TotalServicos DECIMAL(10,2) = 0;
    DECLARE @TotalPecas DECIMAL(10,2) = 0;
    DECLARE @TotalGeral DECIMAL(10,2);
    
    -- Somar serviços
    SELECT @TotalServicos = ISNULL(SUM(ValorTotal), 0)
    FROM ItemOrdemServico
    WHERE OrdemServicoId = @OrdemServicoId;
    
    -- Somar peças
    SELECT @TotalPecas = ISNULL(SUM(ValorTotal), 0)
    FROM ItemPeca
    WHERE OrdemServicoId = @OrdemServicoId;
    
    SET @TotalGeral = @TotalServicos + @TotalPecas;
    
    -- Atualizar valor total na OS
    UPDATE OrdemServico
    SET ValorTotal = @TotalGeral
    WHERE OrdemServicoId = @OrdemServicoId;
    
    -- Retornar resumo
    SELECT 
        @TotalServicos AS TotalServicos,
        @TotalPecas AS TotalPecas,
        @TotalGeral AS TotalGeral;
END
GO

-- ============================================================
-- CONSULTAS DE EXEMPLO
-- ============================================================

-- Listar todas as OS abertas ou em andamento
-- SELECT * FROM vw_OrdemServicoCompleta WHERE Status IN ('Aberta', 'Em Andamento', 'Aguardando Pecas');

-- Ver histórico de um veículo específico
-- SELECT * FROM vw_HistoricoVeiculo WHERE Placa = 'ABC-1D23';

-- Resumo financeiro dos mecânicos
-- SELECT * FROM vw_ResumoFinanceiroMecanico;

-- ============================================================
-- FIM DO SCRIPT
-- ============================================================

PRINT 'Banco de dados OficinaMecanica criado com sucesso!';
PRINT 'Tabelas criadas: Cliente, Mecanico, Veiculo, Servico, OrdemServico, ItemOrdemServico, Peca, ItemPeca';
PRINT 'Views criadas: vw_OrdemServicoCompleta, vw_ResumoFinanceiroMecanico, vw_HistoricoVeiculo';
PRINT 'Procedures criadas: sp_CriarOrdemServico, sp_AtualizarStatusOS, sp_CalcularTotalOS';
GO
