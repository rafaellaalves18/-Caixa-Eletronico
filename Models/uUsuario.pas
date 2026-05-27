unit uUsuario;

interface

type
  TUsuario = class
  private
    FId: Integer;
    FNome: string;
    FSenha: string;
    FSaldoAtualCaixa: Currency;
  public
    constructor Create; overload;
    constructor Create(AId: Integer; const ANome, ASenha: string;
      ASaldoAtualCaixa: Currency); overload;

    property Id: Integer read FId write FId;
    property Nome: string read FNome write FNome;
    property Senha: string read FSenha write FSenha;
    property SaldoAtualCaixa: Currency read FSaldoAtualCaixa write FSaldoAtualCaixa;
  end;

implementation

constructor TUsuario.Create;
begin
  inherited Create;
end;

constructor TUsuario.Create(AId: Integer; const ANome, ASenha: string;
  ASaldoAtualCaixa: Currency);
begin
  inherited Create;
  FId := AId;
  FNome := ANome;
  FSenha := ASenha;
  FSaldoAtualCaixa := ASaldoAtualCaixa;
end;

end.
