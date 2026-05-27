unit uAuditoriaCaixa;

interface

type
  TAuditoriaCaixa = class
  private
    FId: Integer;
    FUsuarioId: Integer;
    FUsuarioNome: string;
    FCaixaId: Integer;
    FEvento: string;
    FDescricao: string;
    FValor: Currency;
    FDataEvento: TDateTime;
  public
    property Id: Integer read FId write FId;
    property UsuarioId: Integer read FUsuarioId write FUsuarioId;
    property UsuarioNome: string read FUsuarioNome write FUsuarioNome;
    property CaixaId: Integer read FCaixaId write FCaixaId;
    property Evento: string read FEvento write FEvento;
    property Descricao: string read FDescricao write FDescricao;
    property Valor: Currency read FValor write FValor;
    property DataEvento: TDateTime read FDataEvento write FDataEvento;
  end;

implementation

end.
