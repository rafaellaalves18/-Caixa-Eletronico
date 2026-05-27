unit uFrmLogin;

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
  uUsuarioService;

type
  TfrmLogin = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    pnlConteudo: TPanel;
    lblUsuario: TLabel;
    edtUsuario: TEdit;
    lblSenha: TLabel;
    edtSenha: TEdit;
    btnEntrar: TButton;
    btnSair: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnEntrarClick(Sender: TObject);
    procedure btnSairClick(Sender: TObject);
  private
    FUsuarioService: TUsuarioService;
  public
  end;

var
  frmLogin: TfrmLogin;

implementation

uses
  uUsuario,
  uFrmPrincipal;

{$R *.dfm}

procedure TfrmLogin.FormCreate(Sender: TObject);
begin
  FUsuarioService := TUsuarioService.Create;
end;

procedure TfrmLogin.FormDestroy(Sender: TObject);
begin
  FUsuarioService.Free;
end;

procedure TfrmLogin.btnEntrarClick(Sender: TObject);
var
  Usuario: TUsuario;
  FrmPrincipal: TfrmPrincipal;
begin
  try
    Usuario := FUsuarioService.AutenticarLogin(edtUsuario.Text, edtSenha.Text);
    try
      Hide;
      FrmPrincipal := TfrmPrincipal.CreateForUsuario(Application, Usuario);
      try
        FrmPrincipal.ShowModal;
      finally
        FrmPrincipal.Free;
        Show;
        edtSenha.Clear;

        if edtUsuario.CanFocus then
          edtUsuario.SetFocus;
      end;
    finally
      Usuario.Free;
    end;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TfrmLogin.btnSairClick(Sender: TObject);
begin
  Close;
end;

end.
