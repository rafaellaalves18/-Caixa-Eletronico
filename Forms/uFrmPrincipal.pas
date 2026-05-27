unit uFrmPrincipal;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  uUsuario;

type
  TfrmPrincipal = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblUsuario: TLabel;
    pnlConteudo: TPanel;
    btnCadastroUsuario: TButton;
    btnCaixa: TButton;
    btnAuditoriaCaixa: TButton;
    btnSair: TButton;
    procedure FormDestroy(Sender: TObject);
    procedure btnCadastroUsuarioClick(Sender: TObject);
    procedure btnCaixaClick(Sender: TObject);
    procedure btnAuditoriaCaixaClick(Sender: TObject);
    procedure btnSairClick(Sender: TObject);
  private
    FUsuario: TUsuario;
  public
    constructor CreateForUsuario(AOwner: TComponent; AUsuario: TUsuario);
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

uses
  uFrmUsuario,
  uFrmCaixa,
  uFrmAuditoriaCaixa;

{$R *.dfm}

constructor TfrmPrincipal.CreateForUsuario(AOwner: TComponent; AUsuario: TUsuario);
begin
  inherited Create(AOwner);

  if AUsuario = nil then
    raise Exception.Create('Usuario nao informado para abrir o sistema.');

  FUsuario := TUsuario.Create(AUsuario.Id, AUsuario.Nome, AUsuario.Senha,
    AUsuario.SaldoAtualCaixa);

  lblUsuario.Caption := Format('Usuario logado: %d - %s',
    [FUsuario.Id, FUsuario.Nome]);
end;

procedure TfrmPrincipal.FormDestroy(Sender: TObject);
begin
  FUsuario.Free;
end;

procedure TfrmPrincipal.btnCadastroUsuarioClick(Sender: TObject);
var
  FrmUsuario: TfrmUsuario;
begin
  FrmUsuario := TfrmUsuario.Create(Self);
  try
    FrmUsuario.ShowModal;
  finally
    FrmUsuario.Free;
  end;
end;

procedure TfrmPrincipal.btnCaixaClick(Sender: TObject);
var
  FrmCaixa: TfrmCaixa;
begin
  FrmCaixa := TfrmCaixa.CreateForUsuario(Self, FUsuario);
  try
    FrmCaixa.ShowModal;
  finally
    FrmCaixa.Free;
  end;
end;

procedure TfrmPrincipal.btnAuditoriaCaixaClick(Sender: TObject);
var
  FrmAuditoriaCaixa: TfrmAuditoriaCaixa;
begin
  FrmAuditoriaCaixa := TfrmAuditoriaCaixa.Create(Self);
  try
    FrmAuditoriaCaixa.ShowModal;
  finally
    FrmAuditoriaCaixa.Free;
  end;
end;

procedure TfrmPrincipal.btnSairClick(Sender: TObject);
begin
  Close;
end;

end.
