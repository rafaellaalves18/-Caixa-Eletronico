unit uDatabase;

interface

uses
  FireDAC.Comp.Client;

type
  TDatabase = class
  private
    class var FDriverLink: TObject;
    class var FWaitCursor: TObject;
    class function BuscarArquivoBanco: string; static;
    class function BuscarBibliotecaCliente: string; static;
    class procedure ConfigurarConexao(AConnection: TFDConnection;
      const ADatabase, AOpenMode: string); static;
    class function ObjetoExiste(AConnection: TFDConnection; const ASql,
      ANome: string): Boolean; static;
    class function TabelaExiste(AConnection: TFDConnection;
      const ANome: string): Boolean; static;
    class function SequenciaExiste(AConnection: TFDConnection;
      const ANome: string): Boolean; static;
    class function TriggerExiste(AConnection: TFDConnection;
      const ANome: string): Boolean; static;
    class function IndiceExiste(AConnection: TFDConnection;
      const ANome: string): Boolean; static;
    class function ExisteRegistro(AConnection: TFDConnection;
      const ASql: string): Boolean; static;
    class function ObterInteiro(AConnection: TFDConnection;
      const ASql: string): Integer; static;
    class procedure CriarSchema(AConnection: TFDConnection); static;
  public
    class function DatabaseFile: string; static;
    class function NewConnection: TFDConnection; static;
    class destructor Destroy;
  end;

implementation

uses
  Data.DB,
  System.SysUtils,
  FireDAC.DApt,
  FireDAC.Comp.UI,
  FireDAC.Stan.Def,
  FireDAC.Stan.Async,
  FireDAC.Phys.FB,
  FireDAC.VCLUI.Wait;

class function TDatabase.BuscarArquivoBanco: string;
var
  BasePath: string;
  Candidate: string;
  I: Integer;
begin
  BasePath := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));

  for I := 0 to 4 do
  begin
    Candidate := IncludeTrailingPathDelimiter(BasePath) +
      'database\CAIXA_ELETRONICO.FDB';

    if FileExists(Candidate) or DirectoryExists(ExtractFilePath(Candidate)) then
      Exit(Candidate);

    BasePath := IncludeTrailingPathDelimiter(
      ExtractFileDir(ExcludeTrailingPathDelimiter(BasePath)));
  end;

  Result := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) +
    'database\CAIXA_ELETRONICO.FDB';
end;

class function TDatabase.DatabaseFile: string;
begin
  Result := BuscarArquivoBanco;
end;

class function TDatabase.BuscarBibliotecaCliente: string;
var
  Candidate: string;
begin
  Candidate := 'C:\Program Files\Firebird\Firebird_3_0\WOW64\fbclient.dll';
  if FileExists(Candidate) then
    Exit(Candidate);

  Candidate := 'C:\Program Files (x86)\Firebird\Firebird_3_0\fbclient.dll';
  if FileExists(Candidate) then
    Exit(Candidate);

  Candidate := 'C:\Program Files\Firebird\Firebird_3_0\fbclient.dll';
  if FileExists(Candidate) then
    Exit(Candidate);

  Result := '';
end;

class procedure TDatabase.ConfigurarConexao(AConnection: TFDConnection;
  const ADatabase, AOpenMode: string);
begin
  AConnection.LoginPrompt := False;
  AConnection.Params.Clear;
  AConnection.Params.DriverID := 'FB';
  AConnection.Params.Database := ADatabase;
  AConnection.Params.UserName := 'SYSDBA';
  AConnection.Params.Password := 'masterkey';
  AConnection.Params.Values['CharacterSet'] := 'UTF8';
  AConnection.Params.Values['Protocol'] := 'TCPIP';
  AConnection.Params.Values['Server'] := 'localhost';
  AConnection.Params.Values['SQLDialect'] := '3';
  AConnection.Params.Values['PageSize'] := '8192';
  AConnection.Params.Values['OpenMode'] := AOpenMode;
end;

class function TDatabase.ObjetoExiste(AConnection: TFDConnection; const ASql,
  ANome: string): Boolean;
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := AConnection;
    Query.SQL.Text := ASql;
    Query.ParamByName('NOME').AsString := UpperCase(ANome);
    Query.Open;
    Result := not Query.IsEmpty;
  finally
    Query.Free;
  end;
end;

class function TDatabase.TabelaExiste(AConnection: TFDConnection;
  const ANome: string): Boolean;
begin
  Result := ObjetoExiste(AConnection,
    'select 1 from RDB$RELATIONS ' +
    'where upper(trim(RDB$RELATION_NAME)) = :NOME ' +
    'and coalesce(RDB$SYSTEM_FLAG, 0) = 0', ANome);
end;

class function TDatabase.SequenciaExiste(AConnection: TFDConnection;
  const ANome: string): Boolean;
begin
  Result := ObjetoExiste(AConnection,
    'select 1 from RDB$GENERATORS ' +
    'where upper(trim(RDB$GENERATOR_NAME)) = :NOME ' +
    'and coalesce(RDB$SYSTEM_FLAG, 0) = 0', ANome);
end;

class function TDatabase.TriggerExiste(AConnection: TFDConnection;
  const ANome: string): Boolean;
begin
  Result := ObjetoExiste(AConnection,
    'select 1 from RDB$TRIGGERS ' +
    'where upper(trim(RDB$TRIGGER_NAME)) = :NOME ' +
    'and coalesce(RDB$SYSTEM_FLAG, 0) = 0', ANome);
end;

class function TDatabase.IndiceExiste(AConnection: TFDConnection;
  const ANome: string): Boolean;
begin
  Result := ObjetoExiste(AConnection,
    'select 1 from RDB$INDICES ' +
    'where upper(trim(RDB$INDEX_NAME)) = :NOME', ANome);
end;

class function TDatabase.ExisteRegistro(AConnection: TFDConnection;
  const ASql: string): Boolean;
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := AConnection;
    Query.SQL.Text := ASql;
    Query.Open;
    Result := not Query.IsEmpty;
  finally
    Query.Free;
  end;
end;

class function TDatabase.ObterInteiro(AConnection: TFDConnection;
  const ASql: string): Integer;
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := AConnection;
    Query.SQL.Text := ASql;
    Query.Open;
    Result := Query.Fields[0].AsInteger;
  finally
    Query.Free;
  end;
end;

class procedure TDatabase.CriarSchema(AConnection: TFDConnection);
var
  MaiorUsuarioId: Integer;
begin
  if not SequenciaExiste(AConnection, 'GEN_USUARIO_ID') then
    AConnection.ExecSQL('create sequence GEN_USUARIO_ID');

  if not SequenciaExiste(AConnection, 'GEN_CAIXA_ABERTURA_ID') then
    AConnection.ExecSQL('create sequence GEN_CAIXA_ABERTURA_ID');

  if not SequenciaExiste(AConnection, 'GEN_CAIXA_DENOMINACAO_ID') then
    AConnection.ExecSQL('create sequence GEN_CAIXA_DENOMINACAO_ID');

  if not SequenciaExiste(AConnection, 'GEN_CAIXA_MOVIMENTO_ID') then
    AConnection.ExecSQL('create sequence GEN_CAIXA_MOVIMENTO_ID');

  if not SequenciaExiste(AConnection, 'GEN_AUDITORIA_CAIXA_ID') then
    AConnection.ExecSQL('create sequence GEN_AUDITORIA_CAIXA_ID');

  if not TabelaExiste(AConnection, 'USUARIO') then
    AConnection.ExecSQL(
      'create table USUARIO (' +
      'ID integer not null, ' +
      'NOME varchar(100) not null, ' +
      'SENHA varchar(100) not null, ' +
      'SALDO_ATUAL_CAIXA numeric(15, 2) default 0 not null, ' +
      'constraint PK_USUARIO primary key (ID), ' +
      'constraint CK_USUARIO_SALDO check (SALDO_ATUAL_CAIXA >= 0))');

  if not TabelaExiste(AConnection, 'CAIXA_ABERTURA') then
    AConnection.ExecSQL(
      'create table CAIXA_ABERTURA (' +
      'ID integer not null, ' +
      'USUARIO_ID integer not null, ' +
      'DATA_ABERTURA timestamp not null, ' +
      'DATA_FECHAMENTO timestamp, ' +
      'SALDO_INICIAL numeric(15, 2) default 0 not null, ' +
      'SALDO_ATUAL numeric(15, 2) default 0 not null, ' +
      'STATUS varchar(10) default ''ABERTO'' not null, ' +
      'constraint PK_CAIXA_ABERTURA primary key (ID), ' +
      'constraint FK_CAIXA_USUARIO foreign key (USUARIO_ID) references USUARIO(ID), ' +
      'constraint CK_CAIXA_STATUS check (STATUS in (''ABERTO'', ''FECHADO'')), ' +
      'constraint CK_CAIXA_SALDO check (SALDO_INICIAL >= 0 and SALDO_ATUAL >= 0))');

  if not TabelaExiste(AConnection, 'CAIXA_DENOMINACAO') then
    AConnection.ExecSQL(
      'create table CAIXA_DENOMINACAO (' +
      'ID integer not null, ' +
      'CAIXA_ID integer not null, ' +
      'VALOR numeric(15, 2) not null, ' +
      'TIPO varchar(10) not null, ' +
      'QUANTIDADE integer default 0 not null, ' +
      'constraint PK_CAIXA_DENOMINACAO primary key (ID), ' +
      'constraint FK_DENOMINACAO_CAIXA foreign key (CAIXA_ID) references CAIXA_ABERTURA(ID), ' +
      'constraint UK_DENOMINACAO_CAIXA_VALOR unique (CAIXA_ID, VALOR), ' +
      'constraint CK_DENOMINACAO_TIPO check (TIPO in (''CEDULA'', ''MOEDA'')), ' +
      'constraint CK_DENOMINACAO_VALOR check (VALOR > 0), ' +
      'constraint CK_DENOMINACAO_QTD check (QUANTIDADE >= 0))');

  if not TabelaExiste(AConnection, 'CAIXA_MOVIMENTO') then
    AConnection.ExecSQL(
      'create table CAIXA_MOVIMENTO (' +
      'ID integer not null, ' +
      'CAIXA_ID integer not null, ' +
      'TIPO_OPERACAO varchar(20) not null, ' +
      'VALOR numeric(15, 2) not null, ' +
      'QUANTIDADE integer not null, ' +
      'DATA_MOVIMENTO timestamp not null, ' +
      'constraint PK_CAIXA_MOVIMENTO primary key (ID), ' +
      'constraint FK_MOVIMENTO_CAIXA foreign key (CAIXA_ID) references CAIXA_ABERTURA(ID), ' +
      'constraint CK_MOVIMENTO_TIPO check (TIPO_OPERACAO in (''ENTRADA'', ''REMOCAO'', ''SAQUE'')), ' +
      'constraint CK_MOVIMENTO_VALOR check (VALOR > 0), ' +
      'constraint CK_MOVIMENTO_QTD check (QUANTIDADE > 0))');

  if not TabelaExiste(AConnection, 'AUDITORIA_CAIXA') then
    AConnection.ExecSQL(
      'create table AUDITORIA_CAIXA (' +
      'ID integer not null, ' +
      'USUARIO_ID integer not null, ' +
      'CAIXA_ID integer, ' +
      'EVENTO varchar(50) not null, ' +
      'DESCRICAO varchar(500), ' +
      'VALOR numeric(15, 2) default 0 not null, ' +
      'DATA_EVENTO timestamp not null, ' +
      'constraint PK_AUDITORIA_CAIXA primary key (ID), ' +
      'constraint FK_AUDITORIA_USUARIO foreign key (USUARIO_ID) references USUARIO(ID), ' +
      'constraint FK_AUDITORIA_CAIXA foreign key (CAIXA_ID) references CAIXA_ABERTURA(ID), ' +
      'constraint CK_AUDITORIA_VALOR check (VALOR >= 0))');

  if not TriggerExiste(AConnection, 'BI_USUARIO') then
    AConnection.ExecSQL(
      'create trigger BI_USUARIO for USUARIO ' +
      'active before insert position 0 ' +
      'as begin ' +
      'if (new.ID is null) then ' +
      'new.ID = next value for GEN_USUARIO_ID; ' +
      'end');

  if not TriggerExiste(AConnection, 'BI_CAIXA_ABERTURA') then
    AConnection.ExecSQL(
      'create trigger BI_CAIXA_ABERTURA for CAIXA_ABERTURA ' +
      'active before insert position 0 ' +
      'as begin ' +
      'if (new.ID is null) then ' +
      'new.ID = next value for GEN_CAIXA_ABERTURA_ID; ' +
      'if (new.DATA_ABERTURA is null) then ' +
      'new.DATA_ABERTURA = current_timestamp; ' +
      'end');

  if not TriggerExiste(AConnection, 'BI_CAIXA_DENOMINACAO') then
    AConnection.ExecSQL(
      'create trigger BI_CAIXA_DENOMINACAO for CAIXA_DENOMINACAO ' +
      'active before insert position 0 ' +
      'as begin ' +
      'if (new.ID is null) then ' +
      'new.ID = next value for GEN_CAIXA_DENOMINACAO_ID; ' +
      'end');

  if not TriggerExiste(AConnection, 'BI_CAIXA_MOVIMENTO') then
    AConnection.ExecSQL(
      'create trigger BI_CAIXA_MOVIMENTO for CAIXA_MOVIMENTO ' +
      'active before insert position 0 ' +
      'as begin ' +
      'if (new.ID is null) then ' +
      'new.ID = next value for GEN_CAIXA_MOVIMENTO_ID; ' +
      'if (new.DATA_MOVIMENTO is null) then ' +
      'new.DATA_MOVIMENTO = current_timestamp; ' +
      'end');

  if not TriggerExiste(AConnection, 'BI_AUDITORIA_CAIXA') then
    AConnection.ExecSQL(
      'create trigger BI_AUDITORIA_CAIXA for AUDITORIA_CAIXA ' +
      'active before insert position 0 ' +
      'as begin ' +
      'if (new.ID is null) then ' +
      'new.ID = next value for GEN_AUDITORIA_CAIXA_ID; ' +
      'if (new.DATA_EVENTO is null) then ' +
      'new.DATA_EVENTO = current_timestamp; ' +
      'end');

  if not IndiceExiste(AConnection, 'IX_CAIXA_USUARIO_STATUS') then
    AConnection.ExecSQL(
      'create index IX_CAIXA_USUARIO_STATUS on CAIXA_ABERTURA (USUARIO_ID, STATUS)');

  if not IndiceExiste(AConnection, 'IX_DENOMINACAO_CAIXA') then
    AConnection.ExecSQL(
      'create index IX_DENOMINACAO_CAIXA on CAIXA_DENOMINACAO (CAIXA_ID)');

  if not IndiceExiste(AConnection, 'IX_MOVIMENTO_CAIXA') then
    AConnection.ExecSQL(
      'create index IX_MOVIMENTO_CAIXA on CAIXA_MOVIMENTO (CAIXA_ID)');

  if not IndiceExiste(AConnection, 'IX_AUDITORIA_DATA') then
    AConnection.ExecSQL(
      'create descending index IX_AUDITORIA_DATA on AUDITORIA_CAIXA (DATA_EVENTO)');

  if not IndiceExiste(AConnection, 'IX_AUDITORIA_USUARIO') then
    AConnection.ExecSQL(
      'create index IX_AUDITORIA_USUARIO on AUDITORIA_CAIXA (USUARIO_ID)');

  if not IndiceExiste(AConnection, 'IX_AUDITORIA_CAIXA') then
    AConnection.ExecSQL(
      'create index IX_AUDITORIA_CAIXA on AUDITORIA_CAIXA (CAIXA_ID)');

  MaiorUsuarioId := ObterInteiro(AConnection,
    'select coalesce(max(ID), 0) from USUARIO');
  AConnection.ExecSQL(Format('set generator GEN_USUARIO_ID to %d',
    [MaiorUsuarioId]));

  if not ExisteRegistro(AConnection,
    'select first 1 ID from USUARIO where upper(NOME) = ''ADMIN''') then
  begin
    AConnection.ExecSQL(
      'insert into USUARIO (NOME, SENHA, SALDO_ATUAL_CAIXA) ' +
      'values (''ADMIN'', ''123'', 0)');

    MaiorUsuarioId := ObterInteiro(AConnection,
      'select coalesce(max(ID), 0) from USUARIO');
    AConnection.ExecSQL(Format('set generator GEN_USUARIO_ID to %d',
      [MaiorUsuarioId]));
  end;
end;

class destructor TDatabase.Destroy;
begin
  FreeAndNil(FWaitCursor);
  FreeAndNil(FDriverLink);
end;

class function TDatabase.NewConnection: TFDConnection;
var
  ArquivoBanco: string;
  OpenMode: string;
begin
  if FDriverLink = nil then
  begin
    FDriverLink := TFDPhysFBDriverLink.Create(nil);

    if BuscarBibliotecaCliente <> '' then
      TFDPhysFBDriverLink(FDriverLink).VendorLib := BuscarBibliotecaCliente;
  end;

  if FWaitCursor = nil then
  begin
    FWaitCursor := TFDGUIxWaitCursor.Create(nil);
    TFDGUIxWaitCursor(FWaitCursor).Provider := 'Forms';
  end;

  ArquivoBanco := DatabaseFile;
  ForceDirectories(ExtractFilePath(ArquivoBanco));

  if FileExists(ArquivoBanco) then
    OpenMode := 'Open'
  else
    OpenMode := 'Create';

  Result := TFDConnection.Create(nil);
  try
    ConfigurarConexao(Result, ArquivoBanco, OpenMode);
    Result.Connected := True;
    CriarSchema(Result);
  except
    Result.Free;
    raise;
  end;
end;

end.
