-- Criação do banco de dados Biblioteca
CREATE SCHEMA Biblioteca;
USE Biblioteca;

-- Criação da tabela ALUNO
CREATE TABLE ALUNO (
    ra VARCHAR(10) PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    telefone VARCHAR(15),
    INDEX idx_nome_aluno (nome),
    INDEX idx_email_aluno (email)
);

-- Criação da tabela LIVRO
CREATE TABLE LIVRO (
    isbn VARCHAR(13) PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    autor VARCHAR(100) NOT NULL,
    paginas INT NOT NULL CHECK (paginas > 0),
    INDEX idx_nome_livro (nome),
    INDEX idx_autor (autor)
);

-- Criação da tabela COLABORADOR
CREATE TABLE COLABORADOR (
    cpf VARCHAR(11) PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    cargo VARCHAR(50) NOT NULL,
    INDEX idx_nome_colaborador (nome),
    INDEX idx_cargo (cargo)
);

-- Criação da tabela EMPRESTIMO
CREATE TABLE EMPRESTIMO (
    id INT AUTO_INCREMENT PRIMARY KEY,
    dataEmprestimo DATE NOT NULL,
    dataDevolucao DATE NOT NULL,
    ra VARCHAR(10) NOT NULL,
    isbn VARCHAR(13) NOT NULL,
    cpf VARCHAR(11) NOT NULL,
    FOREIGN KEY (ra) REFERENCES ALUNO(ra)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (isbn) REFERENCES LIVRO(isbn)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (cpf) REFERENCES COLABORADOR(cpf)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CHECK (dataDevolucao >= dataEmprestimo),
    INDEX idx_data_emprestimo (dataEmprestimo),
    INDEX idx_data_devolucao (dataDevolucao),
    INDEX idx_ra_fk (ra),
    INDEX idx_isbn_fk (isbn),
    INDEX idx_cpf_fk (cpf)
);

-- Inserção de dados de exemplo para teste

-- Inserir alunos
INSERT INTO ALUNO (ra, nome, email, telefone) VALUES
('2024001', 'Ana Silva Santos', 'ana.santos@univ.edu.br', '11987654321'),
('2024002', 'Carlos Oliveira Lima', 'carlos.lima@univ.edu.br', '11876543210'),
('2024003', 'Mariana Costa Souza', 'mariana.souza@univ.edu.br', '11765432109');

-- Inserir livros
INSERT INTO LIVRO (isbn, nome, autor, paginas) VALUES
('9788535902778', 'Sistemas de Banco de Dados', 'Ramez Elmasri', 788),
('9788578611006', 'Engenharia de Software', 'Ian Sommerville', 568),
('9788582604694', 'Algoritmos: Teoria e Prática', 'Thomas H. Cormen', 944),
('9788577807734', 'Redes de Computadores', 'Andrew S. Tanenbaum', 582);

-- Inserir colaboradores  
INSERT INTO COLABORADOR (cpf, nome, email, cargo) VALUES
('12345678901', 'Maria Fernanda Silva', 'maria.silva@univ.edu.br', 'Bibliotecária'),
('98765432101', 'João Carlos Santos', 'joao.santos@univ.edu.br', 'Auxiliar de Biblioteca'),
('11122233344', 'Patricia Costa Lima', 'patricia.lima@univ.edu.br', 'Supervisora');

-- Inserir empréstimos
INSERT INTO EMPRESTIMO (dataEmprestimo, dataDevolucao, ra, isbn, cpf) VALUES
('2024-09-01', '2024-09-15', '2024001', '9788535902778', '12345678901'),
('2024-09-02', '2024-09-16', '2024002', '9788578611006', '12345678901'),
('2024-09-03', '2024-09-17', '2024001', '9788582604694', '98765432101'),
('2024-09-04', '2024-09-18', '2024003', '9788577807734', '11122233344');

-- Consultas de validação do sistema

-- Listar todos os empréstimos com informações completas
SELECT 
    e.id,
    e.dataEmprestimo,
    e.dataDevolucao,
    a.nome AS nome_aluno,
    l.nome AS titulo_livro,
    l.autor,
    c.nome AS colaborador_responsavel
FROM EMPRESTIMO e
JOIN ALUNO a ON e.ra = a.ra
JOIN LIVRO l ON e.isbn = l.isbn  
JOIN COLABORADOR c ON e.cpf = c.cpf
ORDER BY e.dataEmprestimo DESC;

-- Verificar empréstimos em aberto (ainda não devolvidos)
SELECT 
    e.id,
    a.nome AS aluno,
    l.nome AS livro,
    e.dataEmprestimo,
    e.dataDevolucao,
    CASE 
        WHEN e.dataDevolucao < CURDATE() THEN 'ATRASADO'
        ELSE 'NO PRAZO'
    END AS status
FROM EMPRESTIMO e
JOIN ALUNO a ON e.ra = a.ra
JOIN LIVRO l ON e.isbn = l.isbn
WHERE e.dataDevolucao >= CURDATE()
ORDER BY e.dataDevolucao;

-- Livros mais emprestados
SELECT 
    l.isbn,
    l.nome,
    l.autor,
    COUNT(e.id) as total_emprestimos
FROM LIVRO l
LEFT JOIN EMPRESTIMO e ON l.isbn = e.isbn
GROUP BY l.isbn, l.nome, l.autor
ORDER BY total_emprestimos DESC;
