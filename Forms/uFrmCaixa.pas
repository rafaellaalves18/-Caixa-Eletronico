unit uFrmCaixa;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Grids,
  uUsuario,
  uCaixa,
  uCaixaService,
  uAuditoriaCaixaService;

type
  TfrmCaixa = class(TForm)
    pnlTopo: TPanel;
    lblUsuario: TLabel;
    lblStatus: TLabel;
    pnlAcoes: TPanel;
    lblValor: TLabel;
    edtValor: TEdit;
    btnAbertura: TButton;
    btnInserir: TButton;
    btnRemover: TButton;
    btnSacar: TButton;
    btnSair: TButton;
    grdDenominacoes: TStringGrid;
    pnlRodape: TPanel;
    lblSaldoTotal: TLabel;
    edtSaldoTotal: TEdit;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnAberturaClick(Sender: TObject);
    procedure btnInserirClick(Sender: TObject);
    procedure btnRemoverClick(Sender: TObject);
    procedure btnSacarClick(Sender: TObject);
    procedure btnSairClick(Sender: TObject);
  private
    FUsuario: TUsuario;
    FCaixaService: TCaixaService;
    FAuditoriaService: TAuditoriaCaixaService;
    FCaixaId: Integer;

    procedure ConfigurarGrid;
    procedure AtualizarTela;
    procedure AtualizarGrid;
    procedure LimparLinhasGrid;
    procedure GarantirCaixaAberto;
    procedure RegistrarEventoAuditoria(const AEvento, ADescricao: string;
      AValor: Currency = 0);
    function LerValor: Currency;
  public
    constructor CreateForUsuario(AOwner: TComponent; AUsuario: TUsuario);
  end;

var
  frmCaixa: TfrmCaixa;

implementation

uses
  System.Generics.Collections,
  uMoedaUtils;

{$R *.dfm}

constructor TfrmCaixa.CreateForUsuario(AOwner: TComponent; AUsuario: TUsuario);
begin
  inherited Create(AOwner);

  if AUsuario = nil then
    raise Exception.Create('Usuario nao informado para abrir a tela do caixa.');

  FUsuario := TUsuario.Create(AUsuario.Id, AUsuario.Nome, AUsuario.Senha,
    AUsuario.SaldoAtualCaixa);

  lblUsuario.Caption := Format('Usuario: %d - %s', [FUsuario.Id, FUsuario.Nome]);
  AtualizarTela;
  RegistrarEventoAuditoria('ABERTURA_TELA_CAIXA',
    'Tela de contagem de cedulas aberta.');
end;

procedure TfrmCaixa.FormCreate(Sender: TObject);
begin
  FCaixaService := TCaixaService.Create;
  FAuditoriaService := TAuditoriaCaixaService.Create;
  FCaixaId := 0;
  ConfigurarGrid;
  edtSaldoTotal.Text := MoedaParaTexto(0);
end;

procedure TfrmCaixa.FormDestroy(Sender: TObject);
begin
  RegistrarEventoAuditoria('FECHAMENTO_TELA_CAIXA',
    'Tela de contagem de cedulas fechada.');
  FAuditoriaService.Free;
  FUsuario.Free;
  FCaixaService.Free;
end;

procedure TfrmCaixa.ConfigurarGrid;
begin
  grdDenominacoes.ColCount := 4;
  if grdDenominacoes.RowCount < 2 then
    grdDenominacoes.RowCount := 2;
  grdDenominacoes.FixedRows := 1;
  grdDenominacoes.Options := grdDenominacoes.Options + [goRowSelect] -
    [goEditing];

  grdDenominacoes.Cells[0, 0] := 'Valor';
  grdDenominacoes.Cells[1, 0] := 'Tipo';
  grdDenominacoes.Cells[2, 0] := 'Quantidade';
  grdDenominacoes.Cells[3, 0] := 'Total';

  grdDenominacoes.ColWidths[0] := 150;
  grdDenominacoes.ColWidths[1] := 120;
  grdDenominacoes.ColWidths[2] := 120;
  grdDenominacoes.ColWidths[3] := 150;
end;

procedure TfrmCaixa.LimparLinhasGrid;
var
  Coluna: Integer;
  Linha: Integer;
begin
  for Linha := 1 to grdDenominacoes.RowCount - 1 do
    for Coluna := 0 to grdDenominacoes.ColCount - 1 do
      grdDenominacoes.Cells[Coluna, Linha] := '';
end;

procedure TfrmCaixa.AtualizarTela;
var
  CaixaAberto: TCaixaAbertura;
begin
  if FUsuario = nil then
    Exit;

  if FCaixaService = nil then
    Exit;

  CaixaAberto := FCaixaService.ObterCaixaAberto(FUsuario.Id);
  try
    if CaixaAberto = nil then
    begin
      FCaixaId := 0;
      lblStatus.Caption := 'Caixa ainda nao aberto';
    end
    else
    begin
      FCaixaId := CaixaAberto.Id;
      lblStatus.Caption := Format('Caixa %d aberto em %s',
        [FCaixaId, FormatDateTime('dd/mm/yyyy hh:nn', CaixaAberto.DataAbertura)]);
    end;
  finally
    CaixaAberto.Free;
  end;

  AtualizarGrid;
end;

procedure TfrmCaixa.AtualizarGrid;
var
  Denominacoes: TObjectList<TDenominacaoCaixa>;
  I: Integer;
  Linha: Integer;
begin
  if FCaixaId <= 0 then
  begin
    grdDenominacoes.RowCount := 2;
    ConfigurarGrid;
    LimparLinhasGrid;
    edtSaldoTotal.Text := MoedaParaTexto(0);
    Exit;
  end;

  Denominacoes := FCaixaService.ListarDenominacoes(FCaixaId);
  try
    if Denominacoes.Count = 0 then
      grdDenominacoes.RowCount := 2
    else
      grdDenominacoes.RowCount := Denominacoes.Count + 1;

    ConfigurarGrid;
    LimparLinhasGrid;

    for I := 0 to Denominacoes.Count - 1 do
    begin
      Linha := I + 1;
      grdDenominacoes.Cells[0, Linha] := MoedaParaTexto(Denominacoes[I].Valor);
      grdDenominacoes.Cells[1, Linha] := TipoDenominacaoDisplay(Denominacoes[I].Tipo);
      grdDenominacoes.Cells[2, Linha] := IntToStr(Denominacoes[I].Quantidade);
      grdDenominacoes.Cells[3, Linha] := MoedaParaTexto(Denominacoes[I].Total);
    end;

    edtSaldoTotal.Text :=
      MoedaParaTexto(FCaixaService.ObterSaldoTotal(FCaixaId));
  finally
    Denominacoes.Free;
  end;
end;

procedure TfrmCaixa.GarantirCaixaAberto;
begin
  if FCaixaId <= 0 then
    raise Exception.Create('Clique em Abertura de Caixa antes de movimentar.');
end;

procedure TfrmCaixa.RegistrarEventoAuditoria(const AEvento,
  ADescricao: string; AValor: Currency);
begin
  if (FAuditoriaService = nil) or (FUsuario = nil) then
    Exit;

  try
    FAuditoriaService.RegistrarEvento(FUsuario.Id, FCaixaId, AEvento,
      ADescricao, AValor);
  except
    on E: Exception do
      OutputDebugString(PChar('Falha ao registrar auditoria: ' + E.Message));
  end;
end;

function TfrmCaixa.LerValor: Currency;
begin
  Result := TextoParaMoeda(edtValor.Text);
end;

procedure TfrmCaixa.btnAberturaClick(Sender: TObject);
begin
  try
    if FUsuario = nil then
      raise Exception.Create('Usuario nao carregado.');

    FCaixaId := FCaixaService.AbrirCaixa(FUsuario);
    AtualizarTela;
    RegistrarEventoAuditoria('ABERTURA_CAIXA',
      Format('Caixa %d aberto/vinculado ao usuario.', [FCaixaId]));
    ShowMessage('Caixa aberto e vinculado ao usuario.');
  except
    on E: Exception do
    begin
      RegistrarEventoAuditoria('ERRO_ABERTURA_CAIXA', E.Message);
      ShowMessage(E.Message);
    end;
  end;
end;

procedure TfrmCaixa.btnInserirClick(Sender: TObject);
var
  Valor: Currency;
begin
  try
    if FUsuario = nil then
      raise Exception.Create('Usuario nao carregado.');

    GarantirCaixaAberto;
    Valor := LerValor;
    FCaixaService.InserirValor(FCaixaId, FUsuario.Id, Valor);
    AtualizarTela;
    RegistrarEventoAuditoria('INSERCAO_VALOR',
      Format('Valor inserido no caixa: %s.', [MoedaParaTexto(Valor)]), Valor);
    edtValor.SetFocus;
    edtValor.SelectAll;
  except
    on E: Exception do
    begin
      RegistrarEventoAuditoria('ERRO_INSERCAO_VALOR', E.Message);
      ShowMessage(E.Message);
    end;
  end;
end;

procedure TfrmCaixa.btnRemoverClick(Sender: TObject);
var
  Valor: Currency;
begin
  try
    if FUsuario = nil then
      raise Exception.Create('Usuario nao carregado.');

    GarantirCaixaAberto;
    Valor := LerValor;
    FCaixaService.RemoverValor(FCaixaId, FUsuario.Id, Valor);
    AtualizarTela;
    RegistrarEventoAuditoria('REMOCAO_VALOR',
      Format('Valor removido do caixa: %s.', [MoedaParaTexto(Valor)]), Valor);
    edtValor.SetFocus;
    edtValor.SelectAll;
  except
    on E: Exception do
    begin
      RegistrarEventoAuditoria('ERRO_REMOCAO_VALOR', E.Message);
      ShowMessage(E.Message);
    end;
  end;
end;

procedure TfrmCaixa.btnSacarClick(Sender: TObject);
var
  Valor: Currency;
begin
  try
    if FUsuario = nil then
      raise Exception.Create('Usuario nao carregado.');

    GarantirCaixaAberto;
    Valor := LerValor;

    if MessageDlg(Format('Confirmar saque de %s?', [MoedaParaTexto(Valor)]),
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    begin
      RegistrarEventoAuditoria('SAQUE_CANCELADO',
        Format('Saque cancelado pelo usuario: %s.', [MoedaParaTexto(Valor)]),
        Valor);
      Exit;
    end;

    FCaixaService.SacarValor(FCaixaId, FUsuario.Id, Valor);
    AtualizarTela;
    RegistrarEventoAuditoria('SAQUE_REALIZADO',
      Format('Saque realizado no valor de %s.', [MoedaParaTexto(Valor)]),
      Valor);
    edtValor.SetFocus;
    edtValor.SelectAll;
    ShowMessage('Saque realizado com sucesso.');
  except
    on E: Exception do
    begin
      RegistrarEventoAuditoria('ERRO_SAQUE', E.Message);
      ShowMessage(E.Message);
    end;
  end;
end;

procedure TfrmCaixa.btnSairClick(Sender: TObject);
begin
  RegistrarEventoAuditoria('SAIR_TELA_CAIXA',
    'Usuario clicou no botao sair da tela de caixa.');
  Close;
end;

end.
