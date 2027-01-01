<#
.SYNOPSIS
Checks Active Directory FSMO role holders using dcdiag.
#>
param(
    [Parameter(Mandatory = $false)]
    [string]$Server
)

if ($Server) {
    dcdiag /s:$Server /test:knowsofroleholders /v
}
else {
    dcdiag /test:knowsofroleholders /v
}
