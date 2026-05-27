unit uPlanejadorSaque;

interface

uses
  System.Generics.Collections,
  uCaixa;

type
  TQuantidadesPorDenominacao = array of Integer;

  TPlanejadorSaquePorEstoqueDeDenominacoes = class
  private
    class function ConverterParaCentavos(AValor: Currency): Int64; static;
    class procedure OrdenarDenominacoesPorMenorValor(
      ADenominacoes: TObjectList<TDenominacaoCaixa>); static;
    class function TentarMontarPlanoDeSaque(
      ADenominacoesOrdenadas: TObjectList<TDenominacaoCaixa>;
      AIndiceDenominacao: Integer; AValorRestanteCentavos: Int64;
      var AQuantidadesSelecionadas: TQuantidadesPorDenominacao): Boolean; static;
    class procedure AdicionarDenominacaoAoPlano(
      APlanoSaque: TObjectList<TDenominacaoCaixa>;
      ADenominacaoDisponivel: TDenominacaoCaixa; AQuantidade: Integer); static;
  public
    class function MontarPlanoDeSaque(AValorSaque: Currency;
      ADenominacoesDisponiveis: TObjectList<TDenominacaoCaixa>):
      TObjectList<TDenominacaoCaixa>; static;
  end;

implementation

uses
  System.SysUtils;

class function TPlanejadorSaquePorEstoqueDeDenominacoes.ConverterParaCentavos(
  AValor: Currency): Int64;
begin
  Result := Round(AValor * 100);
end;

class procedure
  TPlanejadorSaquePorEstoqueDeDenominacoes.OrdenarDenominacoesPorMenorValor(
    ADenominacoes: TObjectList<TDenominacaoCaixa>);
var
  IndiceAtual: Integer;
  IndiceComparacao: Integer;
begin
  for IndiceAtual := 0 to ADenominacoes.Count - 2 do
    for IndiceComparacao := IndiceAtual + 1 to ADenominacoes.Count - 1 do
      if ADenominacoes[IndiceComparacao].Valor <
        ADenominacoes[IndiceAtual].Valor then
        ADenominacoes.Exchange(IndiceAtual, IndiceComparacao);
end;

class function
  TPlanejadorSaquePorEstoqueDeDenominacoes.TentarMontarPlanoDeSaque(
    ADenominacoesOrdenadas: TObjectList<TDenominacaoCaixa>;
    AIndiceDenominacao: Integer; AValorRestanteCentavos: Int64;
    var AQuantidadesSelecionadas: TQuantidadesPorDenominacao): Boolean;
var
  DenominacaoCentavos: Int64;
  QuantidadeMaximaCalculada: Int64;
  QuantidadeMaximaPossivel: Integer;
  QuantidadeEscolhida: Integer;
begin
  if AValorRestanteCentavos = 0 then
    Exit(True);

  if AIndiceDenominacao >= ADenominacoesOrdenadas.Count then
    Exit(False);

  DenominacaoCentavos := ConverterParaCentavos(
    ADenominacoesOrdenadas[AIndiceDenominacao].Valor);

  if DenominacaoCentavos <= 0 then
    Exit(False);

  QuantidadeMaximaCalculada :=
    AValorRestanteCentavos div DenominacaoCentavos;

  if QuantidadeMaximaCalculada >
    ADenominacoesOrdenadas[AIndiceDenominacao].Quantidade then
    QuantidadeMaximaPossivel :=
      ADenominacoesOrdenadas[AIndiceDenominacao].Quantidade
  else
    QuantidadeMaximaPossivel := Integer(QuantidadeMaximaCalculada);

  // Regra de negocio: consumir o maximo possivel das menores denominacoes.
  // Assim a faixa 20/50/100/200 tambem e testada sempre do menor para o maior.
  for QuantidadeEscolhida := QuantidadeMaximaPossivel downto 0 do
  begin
    AQuantidadesSelecionadas[AIndiceDenominacao] := QuantidadeEscolhida;

    if TentarMontarPlanoDeSaque(ADenominacoesOrdenadas,
      AIndiceDenominacao + 1,
      AValorRestanteCentavos -
        (Int64(QuantidadeEscolhida) * DenominacaoCentavos),
      AQuantidadesSelecionadas) then
      Exit(True);
  end;

  Result := False;
end;

class procedure
  TPlanejadorSaquePorEstoqueDeDenominacoes.AdicionarDenominacaoAoPlano(
    APlanoSaque: TObjectList<TDenominacaoCaixa>;
    ADenominacaoDisponivel: TDenominacaoCaixa; AQuantidade: Integer);
var
  DenominacaoSaque: TDenominacaoCaixa;
begin
  DenominacaoSaque := TDenominacaoCaixa.Create;
  DenominacaoSaque.CaixaId := ADenominacaoDisponivel.CaixaId;
  DenominacaoSaque.Valor := ADenominacaoDisponivel.Valor;
  DenominacaoSaque.Tipo := ADenominacaoDisponivel.Tipo;
  DenominacaoSaque.Quantidade := AQuantidade;
  APlanoSaque.Add(DenominacaoSaque);
end;

class function TPlanejadorSaquePorEstoqueDeDenominacoes.MontarPlanoDeSaque(
  AValorSaque: Currency;
  ADenominacoesDisponiveis: TObjectList<TDenominacaoCaixa>):
  TObjectList<TDenominacaoCaixa>;
var
  DenominacoesOrdenadas: TObjectList<TDenominacaoCaixa>;
  QuantidadesSelecionadas: TQuantidadesPorDenominacao;
  IndiceDenominacao: Integer;
begin
  Result := TObjectList<TDenominacaoCaixa>.Create(True);
  DenominacoesOrdenadas := TObjectList<TDenominacaoCaixa>.Create(False);
  try
    try
      for IndiceDenominacao := 0 to ADenominacoesDisponiveis.Count - 1 do
        if ADenominacoesDisponiveis[IndiceDenominacao].Quantidade > 0 then
          DenominacoesOrdenadas.Add(ADenominacoesDisponiveis[IndiceDenominacao]);

      OrdenarDenominacoesPorMenorValor(DenominacoesOrdenadas);
      SetLength(QuantidadesSelecionadas, DenominacoesOrdenadas.Count);

      if not TentarMontarPlanoDeSaque(DenominacoesOrdenadas, 0,
        ConverterParaCentavos(AValorSaque), QuantidadesSelecionadas) then
        raise Exception.Create(
          'Nao foi possivel realizar o saque. O caixa possui saldo suficiente, ' +
          'mas nao possui cedulas/moedas disponiveis para compor exatamente este valor.');

      for IndiceDenominacao := 0 to DenominacoesOrdenadas.Count - 1 do
        if QuantidadesSelecionadas[IndiceDenominacao] > 0 then
          AdicionarDenominacaoAoPlano(Result,
            DenominacoesOrdenadas[IndiceDenominacao],
            QuantidadesSelecionadas[IndiceDenominacao]);
    finally
      DenominacoesOrdenadas.Free;
    end;
  except
    Result.Free;
    raise;
  end;
end;

end.
