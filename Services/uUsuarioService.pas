unit uUsuarioService;

interface

uses
  uUsuario,
  uUsuarioFiredac;

type
  TUsuarioService = class
  private
    FUsuarioRepository: TUsuarioFiredac;
    procedure ValidarUsuario(AUsuario: TUsuario);
  public
    constructor Create;
    destructor Destroy; override;

    function GerarProximoCodigoUsuario: Integer;
    function Salvar(AUsuario: TUsuario): Integer;
    function Autenticar(AId: Integer; const ASenha: string): TUsuario;
    function AutenticarLogin(const AUsuario, ASenha: string): TUsuario;
    function ObterPorId(AId: Integer): TUsuario;
  end;

implementation

uses
  System.SysUtils;

constructor TUsuarioService.Create;
begin
  inherited Create;
  FUsuarioRepository := TUsuarioFiredac.Create;
end;

destructor TUsuarioService.Destroy;
begin
  FUsuarioRepository.Free;
  inherited;
end;

procedure TUsuarioService.ValidarUsuario(AUsuario: TUsuario);
begin
  if AUsuario = nil then
    raise Exception.Create('Usuario nao informado.');

  if Trim(AUsuario.Nome) = '' then
    raise Exception.Create('Informe o nome do usuario.');

  if Trim(AUsuario.Senha) = '' then
    raise Exception.Create('Informe a senha do usuario.');

  if AUsuario.SaldoAtualCaixa < 0 then
    raise Exception.Create('O saldo atual do caixa nao pode ser negativo.');
end;

function TUsuarioService.GerarProximoCodigoUsuario: Integer;
begin
  Result := FUsuarioRepository.GerarProximoId;
end;

function TUsuarioService.Salvar(AUsuario: TUsuario): Integer;
var
  UsuarioAtual: TUsuario;
begin
  ValidarUsuario(AUsuario);

  UsuarioAtual := nil;
  try
    if AUsuario.Id > 0 then
      UsuarioAtual := FUsuarioRepository.ObterPorId(AUsuario.Id);

    if UsuarioAtual = nil then
      Result := FUsuarioRepository.Inserir(AUsuario)
    else
    begin
      FUsuarioRepository.Atualizar(AUsuario);
      Result := AUsuario.Id;
    end;
  finally
    UsuarioAtual.Free;
  end;
end;

function TUsuarioService.Autenticar(AId: Integer; const ASenha: string): TUsuario;
begin
  if AId <= 0 then
    raise Exception.Create('Informe o ID do usuario.');

  if Trim(ASenha) = '' then
    raise Exception.Create('Informe a senha do usuario.');

  Result := FUsuarioRepository.Autenticar(AId, ASenha);

  if Result = nil then
    raise Exception.Create('Usuario ou senha invalidos.');
end;

function TUsuarioService.AutenticarLogin(const AUsuario,
  ASenha: string): TUsuario;
var
  UsuarioId: Integer;
begin
  if Trim(AUsuario) = '' then
    raise Exception.Create('Informe o usuario.');

  if Trim(ASenha) = '' then
    raise Exception.Create('Informe a senha do usuario.');

  if TryStrToInt(Trim(AUsuario), UsuarioId) then
    Result := FUsuarioRepository.Autenticar(UsuarioId, ASenha)
  else
    Result := FUsuarioRepository.AutenticarPorNome(AUsuario, ASenha);

  if Result = nil then
    raise Exception.Create('Usuario ou senha invalidos.');
end;

function TUsuarioService.ObterPorId(AId: Integer): TUsuario;
begin
  if AId <= 0 then
    raise Exception.Create('Informe um ID de usuario valido.');

  Result := FUsuarioRepository.ObterPorId(AId);
end;

end.
