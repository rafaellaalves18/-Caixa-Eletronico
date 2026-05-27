object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  Caption = 'Caixa Eletronico'
  ClientHeight = 332
  ClientWidth = 520
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 520
    Height = 72
    Align = alTop
    BevelOuter = bvNone
    Caption = ''
    Color = clWhite
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 24
      Top = 13
      Width = 138
      Height = 19
      Caption = 'Menu Principal'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblUsuario: TLabel
      Left = 24
      Top = 43
      Width = 84
      Height = 13
      Caption = 'Usuario logado: -'
    end
  end
  object pnlConteudo: TPanel
    Left = 0
    Top = 72
    Width = 520
    Height = 260
    Align = alClient
    BevelOuter = bvNone
    Caption = ''
    Padding.Left = 24
    Padding.Top = 24
    Padding.Right = 24
    Padding.Bottom = 24
    TabOrder = 1
    object btnCadastroUsuario: TButton
      Left = 24
      Top = 24
      Width = 472
      Height = 42
      Caption = 'Cadastro de Usuario'
      TabOrder = 0
      OnClick = btnCadastroUsuarioClick
    end
    object btnCaixa: TButton
      Left = 24
      Top = 82
      Width = 472
      Height = 42
      Caption = 'Contagem de Cedulas'
      TabOrder = 1
      OnClick = btnCaixaClick
    end
    object btnAuditoriaCaixa: TButton
      Left = 24
      Top = 140
      Width = 472
      Height = 42
      Caption = 'Auditoria do Caixa'
      TabOrder = 2
      OnClick = btnAuditoriaCaixaClick
    end
    object btnSair: TButton
      Left = 406
      Top = 208
      Width = 90
      Height = 28
      Caption = 'Sair'
      TabOrder = 3
      OnClick = btnSairClick
    end
  end
end
