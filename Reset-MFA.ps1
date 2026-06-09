$GroupName = "Reset-MFA"
$ScriptPath = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$LogPath = Join-Path $ScriptPath "Reset-MFA-$(Get-Date -Format 'yyyyMMdd-HHmmss').csv"
$GraphScopes = @(
    "User.Read.All"
    "Group.Read.All"
    "UserAuthenticationMethod.ReadWrite.All"
)

try {
    Write-Host "Conectando ao Microsoft Graph..." -ForegroundColor Cyan
    Connect-MgGraph -Scopes $GraphScopes -NoWelcome -ErrorAction Stop
}
catch {
    Write-Host "Falha ao conectar ao Microsoft Graph: $($_.Exception.Message)" -ForegroundColor Red
    return
}

$Result = @()

$Group = Get-MgGroup -Filter "displayName eq '$GroupName'"

if (-not $Group) {
    Write-Host "Grupo nao encontrado: $GroupName" -ForegroundColor Red
    return
}

$Members = Get-MgGroupMember -GroupId $Group.Id -All

if (-not $Members) {
    Write-Host "Nenhum usuario encontrado no grupo $GroupName." -ForegroundColor Yellow
    return
}

foreach ($Member in $Members) {

    try {
        $User = Get-MgUser -UserId $Member.Id -Property Id,DisplayName,UserPrincipalName

        Write-Host "`nUsuario encontrado: $($User.DisplayName) - $($User.UserPrincipalName)" -ForegroundColor Cyan

        Write-Host "Metodos antes da remocao:" -ForegroundColor Yellow
        Get-MgUserAuthenticationMethod -UserId $User.Id | Format-Table Id, AdditionalProperties

        # Phone/SMS
        try {
            $Methods = Get-MgUserAuthenticationPhoneMethod -UserId $User.Id
            foreach ($Method in $Methods) {
                Write-Host "Removendo Phone/SMS: $($Method.Id)" -ForegroundColor Red
                Remove-MgUserAuthenticationPhoneMethod `
                    -UserId $User.Id `
                    -PhoneAuthenticationMethodId $Method.Id `
                    -Confirm:$false

                $Result += [PSCustomObject]@{
                    DisplayName       = $User.DisplayName
                    UserPrincipalName = $User.UserPrincipalName
                    Acao              = "Remove Phone/SMS"
                    MethodId          = $Method.Id
                    Status            = "Sucesso"
                    Erro              = ""
                    DataHora          = Get-Date
                }
            }
        } catch {
            $Result += [PSCustomObject]@{
                DisplayName       = $User.DisplayName
                UserPrincipalName = $User.UserPrincipalName
                Acao              = "Remove Phone/SMS"
                MethodId          = ""
                Status            = "Erro"
                Erro              = $_.Exception.Message
                DataHora          = Get-Date
            }
        }

        # Microsoft Authenticator
        try {
            $Methods = Get-MgUserAuthenticationMicrosoftAuthenticatorMethod -UserId $User.Id
            foreach ($Method in $Methods) {
                Write-Host "Removendo Microsoft Authenticator: $($Method.Id)" -ForegroundColor Red
                Remove-MgUserAuthenticationMicrosoftAuthenticatorMethod `
                    -UserId $User.Id `
                    -MicrosoftAuthenticatorAuthenticationMethodId $Method.Id `
                    -Confirm:$false

                $Result += [PSCustomObject]@{
                    DisplayName       = $User.DisplayName
                    UserPrincipalName = $User.UserPrincipalName
                    Acao              = "Remove Microsoft Authenticator"
                    MethodId          = $Method.Id
                    Status            = "Sucesso"
                    Erro              = ""
                    DataHora          = Get-Date
                }
            }
        } catch {
            $Result += [PSCustomObject]@{
                DisplayName       = $User.DisplayName
                UserPrincipalName = $User.UserPrincipalName
                Acao              = "Remove Microsoft Authenticator"
                MethodId          = ""
                Status            = "Erro"
                Erro              = $_.Exception.Message
                DataHora          = Get-Date
            }
        }

        # Software OATH
        try {
            $Methods = Get-MgUserAuthenticationSoftwareOathMethod -UserId $User.Id
            foreach ($Method in $Methods) {
                Write-Host "Removendo Software OATH: $($Method.Id)" -ForegroundColor Red
                Remove-MgUserAuthenticationSoftwareOathMethod `
                    -UserId $User.Id `
                    -SoftwareOathAuthenticationMethodId $Method.Id `
                    -Confirm:$false

                $Result += [PSCustomObject]@{
                    DisplayName       = $User.DisplayName
                    UserPrincipalName = $User.UserPrincipalName
                    Acao              = "Remove Software OATH"
                    MethodId          = $Method.Id
                    Status            = "Sucesso"
                    Erro              = ""
                    DataHora          = Get-Date
                }
            }
        } catch {
            $Result += [PSCustomObject]@{
                DisplayName       = $User.DisplayName
                UserPrincipalName = $User.UserPrincipalName
                Acao              = "Remove Software OATH"
                MethodId          = ""
                Status            = "Erro"
                Erro              = $_.Exception.Message
                DataHora          = Get-Date
            }
        }

        # FIDO2
        try {
            $Methods = Get-MgUserAuthenticationFido2Method -UserId $User.Id
            foreach ($Method in $Methods) {
                Write-Host "Removendo FIDO2: $($Method.Id)" -ForegroundColor Red
                Remove-MgUserAuthenticationFido2Method `
                    -UserId $User.Id `
                    -Fido2AuthenticationMethodId $Method.Id `
                    -Confirm:$false

                $Result += [PSCustomObject]@{
                    DisplayName       = $User.DisplayName
                    UserPrincipalName = $User.UserPrincipalName
                    Acao              = "Remove FIDO2"
                    MethodId          = $Method.Id
                    Status            = "Sucesso"
                    Erro              = ""
                    DataHora          = Get-Date
                }
            }
        } catch {
            $Result += [PSCustomObject]@{
                DisplayName       = $User.DisplayName
                UserPrincipalName = $User.UserPrincipalName
                Acao              = "Remove FIDO2"
                MethodId          = ""
                Status            = "Erro"
                Erro              = $_.Exception.Message
                DataHora          = Get-Date
            }
        }

        # Windows Hello for Business
        try {
            $Methods = Get-MgUserAuthenticationWindowsHelloForBusinessMethod -UserId $User.Id
            foreach ($Method in $Methods) {
                Write-Host "Removendo Windows Hello: $($Method.Id)" -ForegroundColor Red
                Remove-MgUserAuthenticationWindowsHelloForBusinessMethod `
                    -UserId $User.Id `
                    -WindowsHelloForBusinessAuthenticationMethodId $Method.Id `
                    -Confirm:$false

                $Result += [PSCustomObject]@{
                    DisplayName       = $User.DisplayName
                    UserPrincipalName = $User.UserPrincipalName
                    Acao              = "Remove Windows Hello"
                    MethodId          = $Method.Id
                    Status            = "Sucesso"
                    Erro              = ""
                    DataHora          = Get-Date
                }
            }
        } catch {
            $Result += [PSCustomObject]@{
                DisplayName       = $User.DisplayName
                UserPrincipalName = $User.UserPrincipalName
                Acao              = "Remove Windows Hello"
                MethodId          = ""
                Status            = "Erro"
                Erro              = $_.Exception.Message
                DataHora          = Get-Date
            }
        }

        # Temporary Access Pass
        try {
            $Methods = Get-MgUserAuthenticationTemporaryAccessPassMethod -UserId $User.Id
            foreach ($Method in $Methods) {
                Write-Host "Removendo Temporary Access Pass: $($Method.Id)" -ForegroundColor Red
                Remove-MgUserAuthenticationTemporaryAccessPassMethod `
                    -UserId $User.Id `
                    -TemporaryAccessPassAuthenticationMethodId $Method.Id `
                    -Confirm:$false

                $Result += [PSCustomObject]@{
                    DisplayName       = $User.DisplayName
                    UserPrincipalName = $User.UserPrincipalName
                    Acao              = "Remove Temporary Access Pass"
                    MethodId          = $Method.Id
                    Status            = "Sucesso"
                    Erro              = ""
                    DataHora          = Get-Date
                }
            }
        } catch {
            $Result += [PSCustomObject]@{
                DisplayName       = $User.DisplayName
                UserPrincipalName = $User.UserPrincipalName
                Acao              = "Remove Temporary Access Pass"
                MethodId          = ""
                Status            = "Erro"
                Erro              = $_.Exception.Message
                DataHora          = Get-Date
            }
        }

        # Revogar sessoes
        try {
            Write-Host "Revogando sessoes ativas..." -ForegroundColor Magenta

            Revoke-MgUserSignInSession -UserId $User.Id | Out-Null

            $Result += [PSCustomObject]@{
                DisplayName       = $User.DisplayName
                UserPrincipalName = $User.UserPrincipalName
                Acao              = "Revoke Sessions"
                MethodId          = ""
                Status            = "Sucesso"
                Erro              = ""
                DataHora          = Get-Date
            }
        } catch {
            $Result += [PSCustomObject]@{
                DisplayName       = $User.DisplayName
                UserPrincipalName = $User.UserPrincipalName
                Acao              = "Revoke Sessions"
                MethodId          = ""
                Status            = "Erro"
                Erro              = $_.Exception.Message
                DataHora          = Get-Date
            }
        }

        Write-Host "Metodos apos remocao:" -ForegroundColor Green
        Get-MgUserAuthenticationMethod -UserId $User.Id | Format-Table Id, AdditionalProperties
    }
    catch {
        $Result += [PSCustomObject]@{
            DisplayName       = ""
            UserPrincipalName = ""
            Acao              = "Processar usuario"
            MethodId          = ""
            Status            = "Erro"
            Erro              = $_.Exception.Message
            DataHora          = Get-Date
        }
    }
}

$Result | Export-Csv $LogPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFinalizado. Log em: $LogPath" -ForegroundColor Green
