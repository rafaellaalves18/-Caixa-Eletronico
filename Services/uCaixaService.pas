unit uCaixaService;

interface

uses
  System.Generics.Collections,
  uUsuario,
  uCaixa,
  uCaixaFiredac,
  uUsuarioFiredac;

type
  TCaixaService = class
  private
    FCaixaRepository: TCaixaFiredac;
    FUsuarioRepository: TUsuarioFiredac;

    function ConverterParaCentavos(AValor: Currency): Int64;
    function NormalizarValorMonetario(AValor: Currency): Currency;
    function IdentificarTipoDenominacao(AValor: Currency): TTipoDenominacao;
    function DenominacaoPermitida(AValor: Currency): Boolean;
    procedure ValidarCaixaAberto(ACaixaId: Integer);
    procedure ValidarValorMonetario(AValor: Currency);
    procedure ValidarDenominacao(AValor: Currency);
    procedure SincronizarSaldoUsuario(AUsuarioId, ACaixaId: Integer);
  public
    constructor Create;
    destructor Destroy; override;

    function AbrirCaixa(AUsuario: TUsuario): Integer;
    function ObterCaixaAberto(AUsuarioId: Integer): TCaixaAbertura;
    function ListarDenominacoes(ACaixaId: Integer): TObjectList<TDenominacaoCaixa>;
    function ObterSaldoTotal(ACaixaId: Integer): Currency;

    procedure InserirValor(ACaixaId, AUsuarioId: Integer; AValor: Currency);
    procedure RemoverValor(ACaixaId, AUsuarioId: Integer; AValor: Currency);
    procedure SacarValor(ACaixaId, AUsuarioId: Integer; AValor: Currency);
  end;

implementation

uses
  System.SysUtils,
  uPlanejadorSaque;

const
  DENOMINACOES_PERMITIDAS: array[0..12] of Currency =
    (200.00, 100.00, 50.00, 20.00, 10.00, 5.00, 2.00,
     1.00, 0.50, 0.25, 0.10, 0.05, 0.01);

constructor TCaixaService.Create;
begin
  inherited Create;
  FCaixaRepository := TCaixaFiredac.Create;
  FUsuarioRepository := TUsuarioFiredac.Create;
end;

destructor TCaixaService.Destroy;
begin
  FUsuarioRepository.Free;
  FCaixaRepository.Free;
  inherited;
end;

function TCaixaService.ConverterParaCentavos(AValor: Currency): Int64;
begin
  Result := Round(AValor * 100);
end;

function TCaixaService.NormalizarValorMonetario(AValor: Currency): Currency;
begin
  Result := ConverterParaCentavos(AValor) / 100;
end;

function TCaixaService.IdentificarTipoDenominacao(
  AValor: Currency): TTipoDenominacao;
begin
  if ConverterParaCentavos(AValor) < 200 then
    Result := tdMoeda
  else
    Result := tdCedula;
end;

function TCaixaService.DenominacaoPermitida(AValor: Currency): Boolean;
var
  I: Integer;
  ValorCentavos: Int64;
begin
  Result := False;
  ValorCentavos := ConverterParaCentavos(AValor);

  for I := Low(DENOMINACOES_PERMITIDAS) to High(DENOMINACOES_PERMITIDAS) do
    if ConverterParaCentavos(DENOMINACOES_PERMITIDAS[I]) = ValorCentavos then
      Exit(True);
end;

procedure TCaixaService.ValidarCaixaAberto(ACaixaId: Integer);
begin
  if ACaixaId <= 0 then
    raise Exception.Create('Abra o caixa antes de movimentar valores.');
end;

procedure TCaixaService.ValidarValorMonetario(AValor: Currency);
begin
  if AValor <= 0 then
    raise Exception.Create('Informe um valor maior que zero.');

  if Abs(AValor - NormalizarValorMonetario(AValor)) > 0.0001 then
    raise Exception.Create('Informe um valor com no maximo duas casas decimais.');
end;

procedure TCaixaService.ValidarDenominacao(AValor: Currency);
begin
  ValidarValorMonetario(AValor);

  if not DenominacaoPermitida(AValor) then
    raise Exception.Create(
      'Valor nao permitido. Use cedulas de 2, 5, 10, 20, 50, 100, 200 ou moedas de 0,01, 0,05, 0,10, 0,25, 0,50, 1,00.');
end;

procedure TCaixaService.SincronizarSaldoUsuario(AUsuarioId, ACaixaId: Integer);
var
  SaldoAtual: Currency;
begin
  SaldoAtual := FCaixaRepository.CalcularSaldo(ACaixaId);
  FUsuarioRepository.AtualizarSaldoCaixa(AUsuarioId, SaldoAtual);
end;

function TCaixaService.AbrirCaixa(AUsuario: TUsuario): Integer;
var
  CaixaAberto: TCaixaAbertura;
begin
  if AUsuario = nil then
    raise Exception.Create('Usuario nao informado.');

  if AUsuario.Id <= 0 then
    raise Exception.Create('Usuario precisa estar salvo para abrir o caixa.');

  CaixaAberto := FCaixaRepository.ObterAbertoPorUsuario(AUsuario.Id);
  try
    if CaixaAberto <> nil then
      Exit(CaixaAberto.Id);
  finally
    CaixaAberto.Free;
  end;

  Result := FCaixaRepository.AbrirCaixa(AUsuario.Id, AUsuario.SaldoAtualCaixa);
end;

function TCaixaService.ObterCaixaAberto(AUsuarioId: Integer): TCaixaAbertura;
begin
  if AUsuarioId <= 0 then
    raise Exception.Create('Usuario invalido para consultar caixa aberto.');

  Result := FCaixaRepository.ObterAbertoPorUsuario(AUsuarioId);
end;

function TCaixaService.ListarDenominacoes(
  ACaixaId: Integer): TObjectList<TDenominacaoCaixa>;
begin
  ValidarCaixaAberto(ACaixaId);
  Result := FCaixaRepository.ListarDenominacoes(ACaixaId);
end;

function TCaixaService.ObterSaldoTotal(ACaixaId: Integer): Currency;
begin
  ValidarCaixaAberto(ACaixaId);
  Result := FCaixaRepository.CalcularSaldo(ACaixaId);
end;

procedure TCaixaService.InserirValor(ACaixaId, AUsuarioId: Integer;
  AValor: Currency);
begin
  ValidarCaixaAberto(ACaixaId);
  ValidarDenominacao(AValor);
  AValor := NormalizarValorMonetario(AValor);

  FCaixaRepository.AdicionarDenominacao(ACaixaId, AValor,
    IdentificarTipoDenominacao(AValor), 1);
  SincronizarSaldoUsuario(AUsuarioId, ACaixaId);
end;

procedure TCaixaService.RemoverValor(ACaixaId, AUsuarioId: Integer;
  AValor: Currency);
begin
  ValidarCaixaAberto(ACaixaId);
  ValidarDenominacao(AValor);
  AValor := NormalizarValorMonetario(AValor);

  FCaixaRepository.RemoverDenominacao(ACaixaId, AValor, 1);
  SincronizarSaldoUsuario(AUsuarioId, ACaixaId);
end;

procedure TCaixaService.SacarValor(ACaixaId, AUsuarioId: Integer;
  AValor: Currency);
var
  DenominacoesDisponiveis: TObjectList<TDenominacaoCaixa>;
  PlanoDeSaque: TObjectList<TDenominacaoCaixa>;

begin
  ValidarCaixaAberto(ACaixaId);
  ValidarValorMonetario(AValor);
  AValor := NormalizarValorMonetario(AValor);

  if FCaixaRepository.CalcularSaldo(ACaixaId) < AValor then
    raise Exception.Create('Saldo insuficiente para realizar o saque.');

  // A validacao do saldo total nao basta: o planejador confirma se o estoque
  // fisico de cedulas/moedas permite compor exatamente o valor solicitado.
  DenominacoesDisponiveis := FCaixaRepository.ListarDenominacoes(ACaixaId);
  PlanoDeSaque := nil;
  try
    PlanoDeSaque :=
      TPlanejadorSaquePorEstoqueDeDenominacoes.MontarPlanoDeSaque(AValor,
        DenominacoesDisponiveis);
    FCaixaRepository.ExecutarSaque(ACaixaId, PlanoDeSaque);
    SincronizarSaldoUsuario(AUsuarioId, ACaixaId);
  finally
    PlanoDeSaque.Free;
    DenominacoesDisponiveis.Free;
  end;
end;

end.
