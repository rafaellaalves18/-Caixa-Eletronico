unit uAuditoriaCaixaService;

interface

uses
  System.Generics.Collections,
  uAuditoriaCaixa,
  uAuditoriaCaixaFiredac;

type
  TAuditoriaCaixaService = class
  private
    FAuditoriaRepository: TAuditoriaCaixaFiredac;
    procedure ValidarEvento(AAuditoria: TAuditoriaCaixa);
  public
    constructor Create;
    destructor Destroy; override;

    procedure RegistrarEvento(AUsuarioId, ACaixaId: Integer;
      const AEvento, ADescricao: string; AValor: Currency = 0);
    function ListarUltimosEventos: TObjectList<TAuditoriaCaixa>;
  end;

implementation

uses
  System.SysUtils;

constructor TAuditoriaCaixaService.Create;
begin
  inherited Create;
  FAuditoriaRepository := TAuditoriaCaixaFiredac.Create;
end;

destructor TAuditoriaCaixaService.Destroy;
begin
  FAuditoriaRepository.Free;
  inherited;
end;

procedure TAuditoriaCaixaService.ValidarEvento(AAuditoria: TAuditoriaCaixa);
begin
  if AAuditoria = nil then
    raise Exception.Create('Evento de auditoria nao informado.');

  if AAuditoria.UsuarioId <= 0 then
    raise Exception.Create('Usuario invalido para auditoria.');

  if Trim(AAuditoria.Evento) = '' then
    raise Exception.Create('Tipo do evento de auditoria nao informado.');
end;

procedure TAuditoriaCaixaService.RegistrarEvento(AUsuarioId, ACaixaId: Integer;
  const AEvento, ADescricao: string; AValor: Currency);
var
  Auditoria: TAuditoriaCaixa;
begin
  Auditoria := TAuditoriaCaixa.Create;
  try
    Auditoria.UsuarioId := AUsuarioId;
    Auditoria.CaixaId := ACaixaId;
    Auditoria.Evento := Copy(Trim(AEvento), 1, 50);
    Auditoria.Descricao := Copy(Trim(ADescricao), 1, 500);
    Auditoria.Valor := AValor;

    ValidarEvento(Auditoria);
    FAuditoriaRepository.Inserir(Auditoria);
  finally
    Auditoria.Free;
  end;
end;

function TAuditoriaCaixaService.ListarUltimosEventos:
  TObjectList<TAuditoriaCaixa>;
begin
  Result := FAuditoriaRepository.ListarUltimosEventos;
end;

end.
