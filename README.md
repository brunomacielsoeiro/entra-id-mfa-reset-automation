# 🔐 Entra ID — MFA Reset Automation

> Projeto de estudos sobre automação de gerenciamento de identidades com PowerShell e Microsoft Entra ID, abordando reset de métodos de autenticação MFA em massa via Microsoft Graph API. Atividade acadêmica para cumprimento de horas complementares.

---

## 📋 Índice

- [Sobre o Projeto](#sobre-o-projeto)
- [O que o script faz](#o-que-o-script-faz)
- [Arquitetura](#arquitetura)
- [Pré-requisitos](#pré-requisitos)
- [Como Usar](#como-usar)
- [Métodos de Autenticação Removidos](#métodos-de-autenticação-removidos)
- [Saída e Logs](#saída-e-logs)
- [Conceitos Entra ID](#conceitos-entra-id)
- [Segurança e Boas Práticas](#segurança-e-boas-práticas)
- [Referências](#referências)

---

## Sobre o Projeto

Em ambientes corporativos, é comum precisar resetar os métodos MFA de usuários em massa — seja por migração de dispositivos, incidentes de segurança ou mudanças de política. Este projeto automatiza esse processo via PowerShell e Microsoft Graph API.

### Problema resolvido

| Sem automação | Com este script |
|--------------|-----------------|
| Resetar MFA um a um no portal | Reset em massa via grupo |
| Minutos por usuário | Segundos por usuário |
| Sem registro de ações | Log CSV completo com auditoria |
| Propenso a erro humano | Consistente e auditável |
| Não escala | Funciona para 10 ou 10.000 usuários |

---

## O que o script faz

```
┌──────────────────────┐
│  1. Conecta ao       │
│     Microsoft Graph  │
│     (OAuth + Scopes) │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│  2. Busca grupo      │
│     "Reset-MFA"      │
│     no Entra ID      │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│  3. Lista membros    │
│     do grupo         │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────────────────────────────┐
│  4. Para cada usuário:                        │
│     • Remove Phone/SMS                        │
│     • Remove Microsoft Authenticator          │
│     • Remove Software OATH (TOTP)             │
│     • Remove FIDO2 (chave de segurança)       │
│     • Remove Windows Hello for Business       │
│     • Remove Temporary Access Pass            │
│     • Revoga todas as sessões ativas          │
└──────────┬───────────────────────────────────┘
           │
           ▼
┌──────────────────────┐
│  5. Exporta log CSV  │
│     com resultado    │
│     de cada ação     │
└──────────────────────┘
```

---

## Arquitetura

```
┌─────────────────────────────────────────────────────────────────┐
│                    Microsoft Entra ID (Azure AD)                  │
│                                                                   │
│  ┌───────────────┐    ┌────────────────────────────────────────┐ │
│  │  Grupo:       │    │  Usuários (membros do grupo):           │ │
│  │  "Reset-MFA"  │───►│  • user1@domain.com                    │ │
│  │               │    │  • user2@domain.com                    │ │
│  │               │    │  • user3@domain.com                    │ │
│  └───────────────┘    │  • ...                                 │ │
│                        └────────────────────────────────────────┘ │
└──────────────────────────┬──────────────────────────────────────┘
                           │ Microsoft Graph API
                           │ (Authentication Methods)
                           │
┌──────────────────────────┴──────────────────────────────────────┐
│  PowerShell Script (Reset-MFA.ps1)                               │
│                                                                   │
│  Módulo: Microsoft.Graph                                          │
│  Scopes: User.Read.All, Group.Read.All,                          │
│          UserAuthenticationMethod.ReadWrite.All                   │
│                                                                   │
│  Output: Reset-MFA-{timestamp}.csv                               │
└─────────────────────────────────────────────────────────────────┘
```

---

## Pré-requisitos

### Ferramentas

| Ferramenta | Versão | Instalação |
|-----------|--------|-----------|
| PowerShell | 7.x ou 5.1 | Nativo Windows |
| Microsoft.Graph module | Latest | `Install-Module Microsoft.Graph` |

### Permissões Microsoft Graph

| Scope | Tipo | Motivo |
|-------|------|--------|
| `User.Read.All` | Application/Delegated | Ler dados dos usuários |
| `Group.Read.All` | Application/Delegated | Ler membros do grupo |
| `UserAuthenticationMethod.ReadWrite.All` | Application/Delegated | Remover métodos MFA |

### Instalação do módulo

```powershell
# Instalar módulo Microsoft Graph
Install-Module Microsoft.Graph -Scope CurrentUser

# Verificar instalação
Get-Module Microsoft.Graph -ListAvailable
```

---

## Como Usar

### 1. Criar grupo no Entra ID

Crie um grupo de segurança chamado `Reset-MFA` no Entra ID e adicione os usuários que precisam ter o MFA resetado.

### 2. Executar o script

```powershell
# Navegar até a pasta do script
cd entra-id-mfa-reset-automation

# Executar
.\Reset-MFA.ps1
```

### 3. Autenticar

O script abrirá uma janela de login. Autentique com uma conta que tenha as permissões necessárias.

### 4. Acompanhar execução

O script exibe no terminal:
- Usuário sendo processado
- Métodos encontrados antes da remoção
- Cada método removido
- Métodos restantes após remoção

### 5. Verificar log

Ao final, um arquivo CSV é gerado com o registro de todas as ações.

---

## Métodos de Autenticação Removidos

| Método | Cmdlet Graph | Descrição |
|--------|-------------|-----------|
| **Phone/SMS** | `Remove-MgUserAuthenticationPhoneMethod` | Verificação por telefone |
| **Microsoft Authenticator** | `Remove-MgUserAuthenticationMicrosoftAuthenticatorMethod` | App Authenticator (push/TOTP) |
| **Software OATH** | `Remove-MgUserAuthenticationSoftwareOathMethod` | Tokens TOTP de terceiros |
| **FIDO2** | `Remove-MgUserAuthenticationFido2Method` | Chaves de segurança físicas |
| **Windows Hello** | `Remove-MgUserAuthenticationWindowsHelloForBusinessMethod` | Biometria/PIN corporativo |
| **Temporary Access Pass** | `Remove-MgUserAuthenticationTemporaryAccessPassMethod` | Passes temporários |

### Ação adicional

| Ação | Cmdlet | Motivo |
|------|--------|--------|
| **Revogar sessões** | `Revoke-MgUserSignInSession` | Força re-autenticação em todos os dispositivos |

---

## Saída e Logs

### Formato do CSV

| Campo | Descrição |
|-------|-----------|
| `DisplayName` | Nome do usuário |
| `UserPrincipalName` | Email/UPN do usuário |
| `Acao` | Tipo de ação executada |
| `MethodId` | ID do método removido |
| `Status` | `Sucesso` ou `Erro` |
| `Erro` | Mensagem de erro (se aplicável) |
| `DataHora` | Timestamp da ação |

### Exemplo de saída

```csv
DisplayName,UserPrincipalName,Acao,MethodId,Status,Erro,DataHora
João Silva,joao@domain.com,Remove Phone/SMS,abc123,Sucesso,,2025-06-08 17:52:02
João Silva,joao@domain.com,Remove Microsoft Authenticator,def456,Sucesso,,2025-06-08 17:52:03
João Silva,joao@domain.com,Revoke Sessions,,Sucesso,,2025-06-08 17:52:04
Maria Costa,maria@domain.com,Remove Phone/SMS,,Erro,Method not found,2025-06-08 17:52:05
```

---

## Conceitos Entra ID

### Microsoft Entra ID (Azure AD)

| Conceito | Descrição |
|----------|-----------|
| **Entra ID** | Serviço de identidade e acesso da Microsoft (antigo Azure AD) |
| **MFA** | Multi-Factor Authentication — segundo fator de autenticação |
| **Microsoft Graph** | API unificada para acessar serviços Microsoft 365 |
| **Authentication Methods** | Métodos registrados para MFA (app, SMS, FIDO2...) |
| **Security Group** | Grupo para controle de acesso e automação |

### Fluxo de MFA

```
Usuário faz login
       │
       ▼
┌──────────────┐
│  1º Fator    │  ← Senha
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  2º Fator    │  ← Authenticator / SMS / FIDO2 / Hello
│  (MFA)       │
└──────┬───────┘
       │
       ▼
   ✅ Acesso concedido
```

### Por que resetar MFA?

| Cenário | Ação |
|---------|------|
| Troca de celular | Reset + recadastro |
| Celular perdido/roubado | Reset + revoke sessions |
| Migração para novo app | Reset do método antigo |
| Incidente de segurança | Reset total + forçar recadastro |
| Onboarding pós-merge | Padronizar métodos |

---

## Segurança e Boas Práticas

### Operação segura

| Prática | Por quê |
|---------|---------|
| Usar grupo dedicado ("Reset-MFA") | Controle de escopo — só reseta quem está no grupo |
| Log de todas as ações | Auditoria e rastreabilidade |
| Revogar sessões após reset | Impede uso com token antigo |
| Executar com conta privilegiada | Princípio do menor privilégio (scopes específicos) |
| Não hardcodar credenciais | OAuth interativo (sem secrets no script) |

### Cuidados

| ⚠️ Atenção | Descrição |
|------------|-----------|
| Comunicar usuários antes | Eles perderão acesso até recadastrar MFA |
| Ter canal de suporte pronto | Usuários precisarão de ajuda para recadastrar |
| Testar com grupo pequeno | Validar em DEV antes de rodar em massa |
| Manter o grupo vazio após uso | Evitar resets acidentais em execuções futuras |

---

## Estrutura do Projeto

```
entra-id-mfa-reset-automation/
├── README.md            ← Este arquivo
├── Reset-MFA.ps1        ← Script PowerShell principal
├── .gitignore           ← Ignora CSVs de log (dados sensíveis)
└── LICENSE
```

---

## Conexão com outros projetos

| Projeto | Relação |
|---------|---------|
| `seguranca-cloud-iam` | IAM e gestão de identidades |
| `fundamentos-devops` | Automação de processos |

---

## Referências

- [Microsoft Graph Authentication Methods API](https://learn.microsoft.com/en-us/graph/api/resources/authenticationmethods-overview)
- [Microsoft.Graph PowerShell Module](https://learn.microsoft.com/en-us/powershell/microsoftgraph/)
- [Entra ID MFA Documentation](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-mfa-howitworks)
- [Manage Authentication Methods](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-mfa-userdevicesettings)

---

## 📄 Licença

MIT License
