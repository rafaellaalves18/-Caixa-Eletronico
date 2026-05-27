unit uAuditoriaCaixaFiredac;

interface

uses
  System.Generics.Collections,
  FireDAC.Comp.Client,
  uAuditoriaCaixa;

type
  TAuditoriaCaixaFiredac = class
  private
    FConnection: TFDConnection;
    function CriarQuery: TFDQuery;
    function MapearAuditoria(AQuery: TFDQuery): TAuditoriaCaixa;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Inserir(AAuditoria: TAuditoriaCaixa);
    function ListarUltimosEventos: TObjectList<TAuditoriaCaixa>;
  end;

implementation

uses
  Data.DB,
  uDatabase;

constructor TAuditoriaCaixaFiredac.Create;
begin
  inherited Create;
  FConnection := TDatabase.NewConnection;
end;

destructor TAuditoriaCaixaFiredac.Destroy;
begin
  FConnection.Free;
  inherited;
end;

function TAuditoriaCaixaFiredac.CriarQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FConnection;
end;

function TAuditoriaCaixaFiredac.MapearAuditoria(
  AQuery: TFDQuery): TAuditoriaCaixa;
begin
  Result := TAuditoriaCaixa.Create;
  Result.Id := AQuery.FieldByName('ID').AsInteger;
  Result.UsuarioId := AQuery.FieldByName('USUARIO_ID').AsInteger;
  Result.UsuarioNome := AQuery.FieldByName('USUARIO_NOME').AsString;
  Result.CaixaId := AQuery.FieldByName('CAIXA_ID').AsInteger;
  Result.Evento := AQuery.FieldByName('EVENTO').AsString;
  Result.Descricao := AQuery.FieldByName('DESCRICAO').AsString;
  Result.Valor := AQuery.FieldByName('VALOR').AsCurrency;
  Result.DataEvento := AQuery.FieldByName('DATA_EVENTO').AsDateTime;
end;

procedure TAuditoriaCaixaFiredac.Inserir(AAuditoria: TAuditoriaCaixa);
var
  Query: TFDQuery;
begin
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'insert into AUDITORIA_CAIXA ' +
      '(USUARIO_ID, CAIXA_ID, EVENTO, DESCRICAO, VALOR, DATA_EVENTO) ' +
      'values (:USUARIO_ID, :CAIXA_ID, :EVENTO, :DESCRICAO, :VALOR, current_timestamp)';
    Query.ParamByName('USUARIO_ID').AsInteger := AAuditoria.UsuarioId;

    if AAuditoria.CaixaId > 0 then
      Query.ParamByName('CAIXA_ID').AsInteger := AAuditoria.CaixaId
    else
      Query.ParamByName('CAIXA_ID').Clear;

    Query.ParamByName('EVENTO').AsString := AAuditoria.Evento;
    Query.ParamByName('DESCRICAO').AsString := AAuditoria.Descricao;
    Query.ParamByName('VALOR').AsCurrency := AAuditoria.Valor;
    Query.ExecSQL;
  finally
    Query.Free;
  end;
end;

function TAuditoriaCaixaFiredac.ListarUltimosEventos:
  TObjectList<TAuditoriaCaixa>;
var
  Query: TFDQuery;
begin
  Result := TObjectList<TAuditoriaCaixa>.Create(True);
  Query := CriarQuery;
  try
    Query.SQL.Text :=
      'select first 500 A.ID, A.USUARIO_ID, U.NOME as USUARIO_NOME, ' +
      'A.CAIXA_ID, A.EVENTO, A.DESCRICAO, A.VALOR, A.DATA_EVENTO ' +
      'from AUDITORIA_CAIXA A ' +
      'join USUARIO U on U.ID = A.USUARIO_ID ' +
      'order by A.DATA_EVENTO desc, A.ID desc';
    Query.Open;

    while not Query.Eof do
    begin
      Result.Add(MapearAuditoria(Query));
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

end.
