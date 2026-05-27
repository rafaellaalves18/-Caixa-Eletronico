# Caixa Eletronico VCL

Aplicacao Delphi XE8 para controle de caixa eletronico, com cadastro/login de usuario, contagem de cedulas/moedas, saque conforme disponibilidade das denominacoes e auditoria das operacoes do caixa.

## Tecnologias

- Delphi XE8
- VCL
- FireDAC
- Firebird
- Componentes nativos do Delphi

## Estrutura

```text
CaixaEletronico.dpr
Forms/
  uFrmUsuario.pas
  uFrmCaixa.pas
Services/
  uUsuarioService.pas
  uCaixaService.pas
Data/
  uUsuarioFiredac.pas
  uCaixaFiredac.pas
  uDatabase.pas
Models/
  uUsuario.pas
  uCaixa.pas
Utils/
  uMoedaUtils.pas
database/
  schema_firebird.sql
```

## Banco Firebird

Crie o arquivo do banco em:

```text
C:\Projeto_Caixa_Eletronico\database\CAIXA_ELETRONICO.FDB
```

Exemplo usando `isql`:

```sql
CREATE DATABASE 'C:\Projeto_Caixa_Eletronico\database\CAIXA_ELETRONICO.FDB'
USER 'SYSDBA' PASSWORD 'masterkey'
DEFAULT CHARACTER SET UTF8;

INPUT C:\Projeto_Caixa_Eletronico\database\schema_firebird.sql;
```

A conexao esta em `Data\uDatabase.pas`. O projeto procura o arquivo `database\CAIXA_ELETRONICO.FDB` a partir da pasta do executavel e tambem em diretorios superiores, para funcionar tanto no IDE quanto no executavel compilado.

O projeto tambem cria o banco e o schema automaticamente via FireDAC na primeira conexao. Para criar sem abrir as telas, compile e execute:

```text
CaixaEletronico.exe --createdb
```

## Fluxo

1. Abra `CaixaEletronico.dproj` ou `CaixaEletronico.dpr` no Delphi XE8.
2. Entre pela tela de login usando o ID ou nome do usuario e a senha.
3. No menu principal, abra `Cadastro de Usuario`, `Contagem de Cedulas` ou `Auditoria do Caixa`.
4. Na tela de caixa, clique em `Abertura de Caixa` para vincular o caixa ao usuario logado.
5. Informe um valor e use `Inserir` ou `Remover` para alterar a contagem.
6. Use `Sacar` para retirar um valor do caixa respeitando as cedulas/moedas disponiveis.

Ao criar/atualizar o banco, o sistema garante um usuario inicial para acesso:

```text
Usuario: ADMIN
Senha: 123
```

## Denominacoes permitidas

- Cedulas: 2, 5, 10, 20, 50, 100, 200
- Moedas: 0,01, 0,05, 0,10, 0,25, 0,50, 1,00

## Observacoes

- A senha esta em texto puro para manter o desafio simples. Em producao, substitua por hash.
- O saldo do usuario e sincronizado com o total contado no caixa apos insercoes, remocoes e saques.
- A regra de saque fica em `Services\uPlanejadorSaque.pas` e consome primeiro as menores denominacoes disponiveis. Assim, na faixa de cedulas 20/50/100/200, o saque prioriza 20, depois 50, depois 100 e por ultimo 200.
- A auditoria do caixa fica em `AUDITORIA_CAIXA` e registra eventos da tela de caixa, como abertura, insercao, remocao, saque, cancelamento, erro e fechamento.
