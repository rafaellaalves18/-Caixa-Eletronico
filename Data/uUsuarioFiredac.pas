unit uUsuarioFiredac;

interface

uses
  FireDAC.Comp.Client,
  uUsuario;

type
  TUsuarioFiredac = class
  private
    FConnection: TFDConnection;
    function CriarQuery: TFDQuery;
    function MapearUsuario(AQuery: TFDQuery): TUsuario;
  public
    constructor Create;
    destructor Destroy; override;

    function GerarProximoId: Integer;
    function Inserir(AUsuario: TUsuario): Integer;
    procedure Atualizar(AUsuario: TUsuario);
    procedure AtualizarSaldoCaixa(AUsuarioId: Integer; ASaldo: Currency);
    function ObterPorId(AId: Integer): TUsuario;
    function Autenticar(AId: Integer; const ASenha: string): TUsuario;
    function AutenticarPorNome(const ANome, ASenha: string): TUsuario;
  end;

implementation

uses
  Data.DB,
  System.SysUtils,
  uDatabase;

constructor TUsuarioFiredac.Create;
begin
  inherited Create;
  FConnection := TDatabase.NewConnection;
end;

destructor TUsuarioFiredac.Destroy;
begin
  FConnection.Free;
  inherited;
end;

function TUsuarioFiredac.CriarQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FConnection;
end;

function TUsuarioFiredac.MapearUsuario(AQuery: TFDQuery): TUsuario;
begin
  Result := TUsuario.Create;
  Result.Id := AQuery.FieldByName('ID').AsInteger;
  Result.Nome := AQuery.FieldByName('NOME').AsString;
  Result.Senha := AQuery.FieldByName('SENHA').AsString;
  Result.SaldoAtualCaixa := AQuery.FieldByName('SALDO_ATUAL_CAIXA').AsCurrency;
end;

function TUsuarioFiredac.GerarProximoId: Integer;
var
  Query: TFDQuery;
begin
  Query := CriarQuery;
  try
    Query.SQL.Text := 'select next value for GEN_USUARIO_ID from RDB$DATABASE';
    Query.Open;
    Result := Query.Fields[0].AsInteger;
  finally
    Query.Free;
  end;
end;

function TUsuarioFiredac.Inserir(AUsuario: TUsuario): Integer;
var
  Query: TFDQuery;
begin
  Query := CriarQuery;
  try
    if AUsuario.Id > 0 then
    begin
      Query.SQL.Text :=
        'insert into USUARIO (ID, NOME, SENHA, SALDO_ATUAL_CAIXA) ' +
        'values (:ID, :NOME, :SENHA, :SALDO) returning ID';
      Query.ParamByName('ID').AsInteger := AUsuario.Id;
    end
    else
    begin
      Query.SQL.Text :=
        'insert into USUARIO (NOME, SENHA, SALDO_ATUAL_CAIXA) ' +
        'values (:NOME, :SENHA, :SALDO) returning ID';
    end;

    Query.ParamByName('NOME').AsString := AUsuario.Nome;
    Query.ParamByName('SENHA').AsString := AUsuario.Senha;
    Query.ParamByName('SALDO').AsCurrency := AUsuario.SaldoAtualCaixa;
    Query.Open;

    Result := Query.FieldByName('ID').AsInteger;
    AUsuario.Id := Result;
  finally
    Query.Free;
  end;
end;

procedure TUsuarioFiredac.Atualizar(AUsuario: TUsuario);
var
  Query: TFDQuery;
begin
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'update USUARIO set NOME = :NOME, SENHA = :SENHA, ' +
      'SALDO_ATUAL_CAIXA = :SALDO where ID = :ID';
    Query.ParamByName('ID').AsInteger := AUsuario.Id;
    Query.ParamByName('NOME').AsString := AUsuario.Nome;
    Query.ParamByName('SENHA').AsString := AUsuario.Senha;
    Query.ParamByName('SALDO').AsCurrency := AUsuario.SaldoAtualCaixa;
    Query.ExecSQL;
  finally
    Query.Free;
  end;
end;

procedure TUsuarioFiredac.AtualizarSaldoCaixa(AUsuarioId: Integer;
  ASaldo: Currency);
var
  Query: TFDQuery;
begin
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'update USUARIO set SALDO_ATUAL_CAIXA = :SALDO where ID = :ID';
    Query.ParamByName('ID').AsInteger := AUsuarioId;
    Query.ParamByName('SALDO').AsCurrency := ASaldo;
    Query.ExecSQL;
  finally
    Query.Free;
  end;
end;

function TUsuarioFiredac.ObterPorId(AId: Integer): TUsuario;
var
  Query: TFDQuery;
begin
  Result := nil;
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'select ID, NOME, SENHA, SALDO_ATUAL_CAIXA from USUARIO where ID = :ID';
    Query.ParamByName('ID').AsInteger := AId;
    Query.Open;

    if not Query.IsEmpty then
      Result := MapearUsuario(Query);
  finally
    Query.Free;
  end;
end;

function TUsuarioFiredac.Autenticar(AId: Integer; const ASenha: string): TUsuario;
var
  Query: TFDQuery;
begin
  Result := nil;
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'select ID, NOME, SENHA, SALDO_ATUAL_CAIXA from USUARIO ' +
      'where ID = :ID and SENHA = :SENHA';
    Query.ParamByName('ID').AsInteger := AId;
    Query.ParamByName('SENHA').AsString := ASenha;
    Query.Open;

    if not Query.IsEmpty then
      Result := MapearUsuario(Query);
  finally
    Query.Free;
  end;
end;

function TUsuarioFiredac.AutenticarPorNome(const ANome,
  ASenha: string): TUsuario;
var
  Query: TFDQuery;
begin
  Result := nil;
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'select first 1 ID, NOME, SENHA, SALDO_ATUAL_CAIXA from USUARIO ' +
      'where upper(NOME) = upper(:NOME) and SENHA = :SENHA ' +
      'order by ID';
    Query.ParamByName('NOME').AsString := Trim(ANome);
    Query.ParamByName('SENHA').AsString := ASenha;
    Query.Open;

    if not Query.IsEmpty then
      Result := MapearUsuario(Query);
  finally
    Query.Free;
  end;
end;

end.
