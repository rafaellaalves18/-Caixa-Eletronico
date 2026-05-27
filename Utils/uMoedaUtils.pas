unit uMoedaUtils;

interface

function TextoParaMoeda(const ATexto: string): Currency;
function MoedaParaTexto(AValor: Currency): string;

implementation

uses
  System.SysUtils;

function TextoParaMoeda(const ATexto: string): Currency;
var
  Texto: string;
  FormatSettingsBR: TFormatSettings;
  FormatSettingsUS: TFormatSettings;
begin
  Texto := Trim(ATexto);
  Texto := StringReplace(Texto, 'R$', '', [rfReplaceAll, rfIgnoreCase]);
  Texto := Trim(Texto);

  if Texto = '' then
    Exit(0);

  if TryStrToCurr(Texto, Result) then
    Exit;

  FormatSettingsBR := TFormatSettings.Create('pt-BR');
  if TryStrToCurr(Texto, Result, FormatSettingsBR) then
    Exit;

  FormatSettingsUS := TFormatSettings.Create('en-US');
  if TryStrToCurr(Texto, Result, FormatSettingsUS) then
    Exit;

  raise Exception.CreateFmt('Valor monetario invalido: %s', [ATexto]);
end;

function MoedaParaTexto(AValor: Currency): string;
begin
  Result := 'R$ ' + FormatCurr('#,##0.00', AValor);
end;

end.
