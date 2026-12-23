# PowerShell settings for every machine
if (Get-Module PSReadLine) {                                     # only when you type, never in a script
    Set-PSReadLineOption -PredictionSource History               # suggest commands you typed before
    Set-PSReadLineOption -PredictionViewStyle ListView           # show the suggestions as a list
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete     # Tab shows every choice to pick from
}
