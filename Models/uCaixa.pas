unit uCaixa;

interface

type
  TTipoDenominacao = (tdCedula, tdMoeda);

  TCaixaAbertura = class
  private
    FId: Integer;
    FUsuarioId: Integer;
    FDataAbertura: TDateTime;
    FSaldoInicial: Currency;
    FSaldoAtual: Currency;
    FStatus: string;
  public
    property Id: Integer read FId write FId;
    property UsuarioId: Integer read FUsuarioId write FUsuarioId;
    property DataAbertura: TDateTime read FDataAbertura write FDataAbertura;
    property SaldoInicial: Currency read FSaldoInicial write FSaldoInicial;
    property SaldoAtual: Currency read FSaldoAtual write FSaldoAtual;
    property Status: string read FStatus write FStatus;
  end;

  TDenominacaoCaixa = class
  private
    FId: Integer;
    FCaixaId: Integer;
    FValor: Currency;
    FTipo: TTipoDenominacao;
    FQuantidade: Integer;
    function GetTotal: Currency;
  public
    property Id: Integer read FId write FId;
    property CaixaId: Integer read FCaixaId write FCaixaId;
    property Valor: Currency read FValor write FValor;
    property Tipo: TTipoDenominacao read FTipo write FTipo;
    property Quantidade: Integer read FQuantidade write FQuantidade;
    property Total: Currency read GetTotal;
  end;

function TipoDenominacaoToDb(ATipo: TTipoDenominacao): string;
function TipoDenominacaoFromDb(const AValue: string): TTipoDenominacao;
function TipoDenominacaoDisplay(ATipo: TTipoDenominacao): string;

implementation

uses
  System.SysUtils;

function TDenominacaoCaixa.GetTotal: Currency;
begin
  Result := FValor * FQuantidade;
end;

function TipoDenominacaoToDb(ATipo: TTipoDenominacao): string;
begin
  case ATipo of
    tdCedula:
      Result := 'CEDULA';
  else
    Result := 'MOEDA';
  end;
end;

function TipoDenominacaoFromDb(const AValue: string): TTipoDenominacao;
begin
  if SameText(AValue, 'CEDULA') then
    Result := tdCedula
  else
    Result := tdMoeda;
end;

function TipoDenominacaoDisplay(ATipo: TTipoDenominacao): string;
begin
  case ATipo of
    tdCedula:
      Result := 'Cedula';
  else
    Result := 'Moeda';
  end;
end;

end.
