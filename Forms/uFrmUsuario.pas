unit uFrmUsuario;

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
  uUsuario,
  uUsuarioService;

type
  TfrmUsuario = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    pnlConteudo: TPanel;
    lblId: TLabel;
    edtId: TEdit;
    lblNome: TLabel;
    edtNome: TEdit;
    lblSenha: TLabel;
    edtSenha: TEdit;
    lblSaldo: TLabel;
    edtSaldo: TEdit;
    btnNovo: TButton;
    btnSalvar: TButton;
    btnSair: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnSairClick(Sender: TObject);
  private
    FUsuarioService: TUsuarioService;
    function LerId: Integer;
    function LerUsuarioDaTela: TUsuario;
    procedure PrepararNovoCadastro;
  public
  end;

var
  frmUsuario: TfrmUsuario;

implementation

uses
  uMoedaUtils;

{$R *.dfm}

procedure TfrmUsuario.FormCreate(Sender: TObject);
begin
  FUsuarioService := TUsuarioService.Create;
  edtId.ReadOnly := True;
  btnNovoClick(btnNovo);
end;

procedure TfrmUsuario.FormDestroy(Sender: TObject);
begin
  FUsuarioService.Free;
end;

function TfrmUsuario.LerId: Integer;
begin
  Result := 0;

  if Trim(edtId.Text) = '' then
    Exit;

  if not TryStrToInt(Trim(edtId.Text), Result) then
    raise Exception.Create('ID invalido.');
end;

function TfrmUsuario.LerUsuarioDaTela: TUsuario;
begin
  Result := TUsuario.Create;
  Result.Id := LerId;
  Result.Nome := Trim(edtNome.Text);
  Result.Senha := edtSenha.Text;
  Result.SaldoAtualCaixa := TextoParaMoeda(edtSaldo.Text);
end;

procedure TfrmUsuario.PrepararNovoCadastro;
begin
  edtId.Text := IntToStr(FUsuarioService.GerarProximoCodigoUsuario);
  edtNome.Clear;
  edtSenha.Clear;
  edtSaldo.Text := MoedaParaTexto(0);
end;

procedure TfrmUsuario.btnNovoClick(Sender: TObject);
begin
  try
    PrepararNovoCadastro;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TfrmUsuario.btnSalvarClick(Sender: TObject);
var
  Usuario: TUsuario;
  IdGerado: Integer;
begin
  try
    Usuario := LerUsuarioDaTela;
    try
      IdGerado := FUsuarioService.Salvar(Usuario);
      edtId.Text := IntToStr(IdGerado);
      edtSaldo.Text := MoedaParaTexto(Usuario.SaldoAtualCaixa);
      ShowMessage('Usuario salvo com sucesso.');
    finally
      Usuario.Free;
    end;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TfrmUsuario.btnSairClick(Sender: TObject);
begin
  Close;
end;

end.
