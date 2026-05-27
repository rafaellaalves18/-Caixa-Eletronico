program CaixaEletronico;

uses
  System.SysUtils,
  Vcl.Forms,
  uFrmLogin in 'Forms\uFrmLogin.pas' {frmLogin},
  uFrmPrincipal in 'Forms\uFrmPrincipal.pas' {frmPrincipal},
  uFrmUsuario in 'Forms\uFrmUsuario.pas' {frmUsuario},
  uFrmCaixa in 'Forms\uFrmCaixa.pas' {frmCaixa},
  uFrmAuditoriaCaixa in 'Forms\uFrmAuditoriaCaixa.pas' {frmAuditoriaCaixa},
  uUsuario in 'Models\uUsuario.pas',
  uCaixa in 'Models\uCaixa.pas',
  uAuditoriaCaixa in 'Models\uAuditoriaCaixa.pas',
  uMoedaUtils in 'Utils\uMoedaUtils.pas',
  uDatabase in 'Data\uDatabase.pas',
  uUsuarioFiredac in 'Data\uUsuarioFiredac.pas',
  uCaixaFiredac in 'Data\uCaixaFiredac.pas',
  uAuditoriaCaixaFiredac in 'Data\uAuditoriaCaixaFiredac.pas',
  uUsuarioService in 'Services\uUsuarioService.pas',
  uPlanejadorSaque in 'Services\uPlanejadorSaque.pas',
  uAuditoriaCaixaService in 'Services\uAuditoriaCaixaService.pas',
  uCaixaService in 'Services\uCaixaService.pas';

begin
  if FindCmdLineSwitch('createdb', True) or
     FindCmdLineSwitch('criarbanco', True) or
     SameText(ParamStr(1), '--createdb') or
     SameText(ParamStr(1), '--criarbanco') then
  begin
    TDatabase.NewConnection.Free;
    Exit;
  end;

  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'Caixa Eletronico';
  Application.CreateForm(TfrmLogin, frmLogin);
  Application.Run;
end.
