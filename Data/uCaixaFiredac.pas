unit uCaixaFiredac;

interface

uses
  System.Generics.Collections,
  FireDAC.Comp.Client,
  uCaixa;

type
  TCaixaFiredac = class
  private
    FConnection: TFDConnection;
    function CriarQuery: TFDQuery;
    function MapearCaixa(AQuery: TFDQuery): TCaixaAbertura;
    function MapearDenominacao(AQuery: TFDQuery): TDenominacaoCaixa;
    procedure InternalAdicionarDenominacao(ACaixaId: Integer; AValor: Currency;
      ATipo: TTipoDenominacao; AQuantidade: Integer);
    procedure InternalRemoverDenominacao(ACaixaId: Integer; AValor: Currency;
      AQuantidade: Integer; const AOperacao: string);
    procedure InternalRegistrarMovimento(ACaixaId: Integer; const AOperacao: string;
      AValor: Currency; AQuantidade: Integer);
    procedure InternalAtualizarSaldo(ACaixaId: Integer);
  public
    constructor Create;
    destructor Destroy; override;

    function AbrirCaixa(AUsuarioId: Integer; ASaldoInicial: Currency): Integer;
    function ObterAbertoPorUsuario(AUsuarioId: Integer): TCaixaAbertura;
    function ListarDenominacoes(ACaixaId: Integer): TObjectList<TDenominacaoCaixa>;
    function CalcularSaldo(ACaixaId: Integer): Currency;

    procedure AdicionarDenominacao(ACaixaId: Integer; AValor: Currency;
      ATipo: TTipoDenominacao; AQuantidade: Integer);
    procedure RemoverDenominacao(ACaixaId: Integer; AValor: Currency;
      AQuantidade: Integer);
    procedure ExecutarSaque(ACaixaId: Integer;
      ASaques: TObjectList<TDenominacaoCaixa>);
  end;

implementation

uses
  Data.DB,
  System.SysUtils,
  uDatabase;

constructor TCaixaFiredac.Create;
begin
  inherited Create;
  FConnection := TDatabase.NewConnection;
end;

destructor TCaixaFiredac.Destroy;
begin
  FConnection.Free;
  inherited;
end;

function TCaixaFiredac.CriarQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FConnection;
end;

function TCaixaFiredac.MapearCaixa(AQuery: TFDQuery): TCaixaAbertura;
begin
  Result := TCaixaAbertura.Create;
  Result.Id := AQuery.FieldByName('ID').AsInteger;
  Result.UsuarioId := AQuery.FieldByName('USUARIO_ID').AsInteger;
  Result.DataAbertura := AQuery.FieldByName('DATA_ABERTURA').AsDateTime;
  Result.SaldoInicial := AQuery.FieldByName('SALDO_INICIAL').AsCurrency;
  Result.SaldoAtual := AQuery.FieldByName('SALDO_ATUAL').AsCurrency;
  Result.Status := AQuery.FieldByName('STATUS').AsString;
end;

function TCaixaFiredac.MapearDenominacao(AQuery: TFDQuery): TDenominacaoCaixa;
begin
  Result := TDenominacaoCaixa.Create;
  Result.Id := AQuery.FieldByName('ID').AsInteger;
  Result.CaixaId := AQuery.FieldByName('CAIXA_ID').AsInteger;
  Result.Valor := AQuery.FieldByName('VALOR').AsCurrency;
  Result.Tipo := TipoDenominacaoFromDb(AQuery.FieldByName('TIPO').AsString);
  Result.Quantidade := AQuery.FieldByName('QUANTIDADE').AsInteger;
end;

function TCaixaFiredac.AbrirCaixa(AUsuarioId: Integer;
  ASaldoInicial: Currency): Integer;
var
  Query: TFDQuery;
begin
  Result := 0;
  Query := CriarQuery;
  try
    FConnection.StartTransaction;
    try
      Query.SQL.Text :=
        'insert into CAIXA_ABERTURA ' +
        '(USUARIO_ID, DATA_ABERTURA, SALDO_INICIAL, SALDO_ATUAL, STATUS) ' +
        'values (:USUARIO_ID, current_timestamp, :SALDO_INICIAL, 0, ''ABERTO'') ' +
        'returning ID';
      Query.ParamByName('USUARIO_ID').AsInteger := AUsuarioId;
      Query.ParamByName('SALDO_INICIAL').AsCurrency := ASaldoInicial;
      Query.Open;
      Result := Query.FieldByName('ID').AsInteger;
      FConnection.Commit;
    except
      FConnection.Rollback;
      raise;
    end;
  finally
    Query.Free;
  end;
end;

function TCaixaFiredac.ObterAbertoPorUsuario(AUsuarioId: Integer): TCaixaAbertura;
var
  Query: TFDQuery;
begin
  Result := nil;
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'select ID, USUARIO_ID, DATA_ABERTURA, SALDO_INICIAL, SALDO_ATUAL, STATUS ' +
      'from CAIXA_ABERTURA where USUARIO_ID = :USUARIO_ID and STATUS = ''ABERTO'' ' +
      'order by DATA_ABERTURA desc';
    Query.ParamByName('USUARIO_ID').AsInteger := AUsuarioId;
    Query.Open;

    if not Query.IsEmpty then
      Result := MapearCaixa(Query);
  finally
    Query.Free;
  end;
end;

function TCaixaFiredac.ListarDenominacoes(
  ACaixaId: Integer): TObjectList<TDenominacaoCaixa>;
var
  Query: TFDQuery;
begin
  Result := TObjectList<TDenominacaoCaixa>.Create(True);
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'select ID, CAIXA_ID, VALOR, TIPO, QUANTIDADE ' +
      'from CAIXA_DENOMINACAO where CAIXA_ID = :CAIXA_ID ' +
      'order by VALOR desc';
    Query.ParamByName('CAIXA_ID').AsInteger := ACaixaId;
    Query.Open;

    while not Query.Eof do
    begin
      Result.Add(MapearDenominacao(Query));
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

function TCaixaFiredac.CalcularSaldo(ACaixaId: Integer): Currency;
var
  Query: TFDQuery;
begin
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'select coalesce(sum(VALOR * QUANTIDADE), 0) as SALDO ' +
      'from CAIXA_DENOMINACAO where CAIXA_ID = :CAIXA_ID';
    Query.ParamByName('CAIXA_ID').AsInteger := ACaixaId;
    Query.Open;
    Result := Query.FieldByName('SALDO').AsCurrency;
  finally
    Query.Free;
  end;
end;

procedure TCaixaFiredac.InternalRegistrarMovimento(ACaixaId: Integer;
  const AOperacao: string; AValor: Currency; AQuantidade: Integer);
var
  Query: TFDQuery;
begin
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'insert into CAIXA_MOVIMENTO ' +
      '(CAIXA_ID, TIPO_OPERACAO, VALOR, QUANTIDADE, DATA_MOVIMENTO) ' +
      'values (:CAIXA_ID, :TIPO_OPERACAO, :VALOR, :QUANTIDADE, current_timestamp)';
    Query.ParamByName('CAIXA_ID').AsInteger := ACaixaId;
    Query.ParamByName('TIPO_OPERACAO').AsString := AOperacao;
    Query.ParamByName('VALOR').AsCurrency := AValor;
    Query.ParamByName('QUANTIDADE').AsInteger := AQuantidade;
    Query.ExecSQL;
  finally
    Query.Free;
  end;
end;

procedure TCaixaFiredac.InternalAtualizarSaldo(ACaixaId: Integer);
var
  Query: TFDQuery;
begin
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'update CAIXA_ABERTURA set SALDO_ATUAL = ' +
      '(select coalesce(sum(VALOR * QUANTIDADE), 0) ' +
      'from CAIXA_DENOMINACAO where CAIXA_ID = :CAIXA_ID) ' +
      'where ID = :CAIXA_ID';
    Query.ParamByName('CAIXA_ID').AsInteger := ACaixaId;
    Query.ExecSQL;
  finally
    Query.Free;
  end;
end;

procedure TCaixaFiredac.InternalAdicionarDenominacao(ACaixaId: Integer;
  AValor: Currency; ATipo: TTipoDenominacao; AQuantidade: Integer);
var
  Query: TFDQuery;
begin
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'update CAIXA_DENOMINACAO set QUANTIDADE = QUANTIDADE + :QUANTIDADE ' +
      'where CAIXA_ID = :CAIXA_ID and VALOR = :VALOR';
    Query.ParamByName('CAIXA_ID').AsInteger := ACaixaId;
    Query.ParamByName('VALOR').AsCurrency := AValor;
    Query.ParamByName('QUANTIDADE').AsInteger := AQuantidade;
    Query.ExecSQL;

    if Query.RowsAffected = 0 then
    begin
      Query.SQL.Text :=
        'insert into CAIXA_DENOMINACAO ' +
        '(CAIXA_ID, VALOR, TIPO, QUANTIDADE) ' +
        'values (:CAIXA_ID, :VALOR, :TIPO, :QUANTIDADE)';
      Query.ParamByName('CAIXA_ID').AsInteger := ACaixaId;
      Query.ParamByName('VALOR').AsCurrency := AValor;
      Query.ParamByName('TIPO').AsString := TipoDenominacaoToDb(ATipo);
      Query.ParamByName('QUANTIDADE').AsInteger := AQuantidade;
      Query.ExecSQL;
    end;
  finally
    Query.Free;
  end;

  InternalRegistrarMovimento(ACaixaId, 'ENTRADA', AValor, AQuantidade);
end;

procedure TCaixaFiredac.InternalRemoverDenominacao(ACaixaId: Integer;
  AValor: Currency; AQuantidade: Integer; const AOperacao: string);
var
  Query: TFDQuery;
begin
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'update CAIXA_DENOMINACAO set QUANTIDADE = QUANTIDADE - :QUANTIDADE ' +
      'where CAIXA_ID = :CAIXA_ID and VALOR = :VALOR ' +
      'and QUANTIDADE >= :QUANTIDADE';
    Query.ParamByName('CAIXA_ID').AsInteger := ACaixaId;
    Query.ParamByName('VALOR').AsCurrency := AValor;
    Query.ParamByName('QUANTIDADE').AsInteger := AQuantidade;
    Query.ExecSQL;

    if Query.RowsAffected = 0 then
      raise Exception.Create('Quantidade insuficiente para remover este valor.');

    Query.SQL.Text :=
      'delete from CAIXA_DENOMINACAO ' +
      'where CAIXA_ID = :CAIXA_ID and VALOR = :VALOR and QUANTIDADE <= 0';
    Query.ParamByName('CAIXA_ID').AsInteger := ACaixaId;
    Query.ParamByName('VALOR').AsCurrency := AValor;
    Query.ExecSQL;
  finally
    Query.Free;
  end;

  InternalRegistrarMovimento(ACaixaId, AOperacao, AValor, AQuantidade);
end;

procedure TCaixaFiredac.AdicionarDenominacao(ACaixaId: Integer;
  AValor: Currency; ATipo: TTipoDenominacao; AQuantidade: Integer);
begin
  FConnection.StartTransaction;
  try
    InternalAdicionarDenominacao(ACaixaId, AValor, ATipo, AQuantidade);
    InternalAtualizarSaldo(ACaixaId);
    FConnection.Commit;
  except
    FConnection.Rollback;
    raise;
  end;
end;

procedure TCaixaFiredac.RemoverDenominacao(ACaixaId: Integer; AValor: Currency;
  AQuantidade: Integer);
begin
  FConnection.StartTransaction;
  try
    InternalRemoverDenominacao(ACaixaId, AValor, AQuantidade, 'REMOCAO');
    InternalAtualizarSaldo(ACaixaId);
    FConnection.Commit;
  except
    FConnection.Rollback;
    raise;
  end;
end;

procedure TCaixaFiredac.ExecutarSaque(ACaixaId: Integer;
  ASaques: TObjectList<TDenominacaoCaixa>);
var
  I: Integer;
begin
  FConnection.StartTransaction;
  try
    for I := 0 to ASaques.Count - 1 do
      InternalRemoverDenominacao(ACaixaId, ASaques[I].Valor,
        ASaques[I].Quantidade, 'SAQUE');

    InternalAtualizarSaldo(ACaixaId);
    FConnection.Commit;
  except
    FConnection.Rollback;
    raise;
  end;
end;

end.
