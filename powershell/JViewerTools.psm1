function Save-JViewerCredential {
    param (
        [string]$Ip,
        [string]$Username,
        [string]$Password
    )
    $target = "JViewer:$Ip|$Username"
    cmdkey /add:$target /user:$Username /pass:$Password > $null
}

function Get-JViewerCredential {
    param (
        [string]$Ip,
        [string]$Username
    )
    $target = "JViewer:$Ip|$Username"
    $output = cmdkey /list:$target 2>&1
    if ($output -match "User: (.+)") {
        return $Matches[1]
    } else {
        return $null
    }
}

function Start-JViewer {
    param (
        [string]$Ip,
        [string]$Username,
        [string]$Password
    )

    if (-not $Password) {
        $Password = Get-JViewerCredential -Ip $Ip -Username $Username
    }

    if (-not $Password) {
        throw "Пароль не передан и не найден в Credential Manager"
    }

    $jnlp = "$env:TEMP\jviewer_$Ip.jnlp"
    $body = "WEBVAR_USERNAME=$Username&WEBVAR_PASSWORD=$Password"
    $headers = @{ "Content-Type" = "application/x-www-form-urlencoded" }

    $response = Invoke-WebRequest -Uri "https://$Ip/rpc/WEBSES/create.asp" -Method POST -Body $body -Headers $headers -UseBasicParsing -SkipCertificateCheck
    if ($response.Content -notmatch "'SESSION_COOKIE' : '([^']+)'") {
        throw "Авторизация не удалась"
    }
    $session = $matches[1]

    Invoke-WebRequest -Uri "https://$Ip/Java/jviewer.jnlp" `
        -Headers @{ "Cookie" = "SessionCookie=$session; Username=$Username; test=1;" } `
        -OutFile $jnlp -UseBasicParsing -SkipCertificateCheck

    & javaws $jnlp
}
