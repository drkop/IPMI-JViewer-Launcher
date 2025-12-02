$dest = "$env:USERPROFILE\Documents\WindowsPowerShell\Modules\JViewerTools"
New-Item -ItemType Directory -Path $dest -Force | Out-Null
Copy-Item -Path ".\JViewerTools.psm1" -Destination $dest
Write-Output "Модуль установлен. Используйте: `Import-Module JViewerTools`"
