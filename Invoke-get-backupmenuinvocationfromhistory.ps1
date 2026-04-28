$__extractedFunctionName = 'Get-BackupMenuInvocationFromHistory'
$__extractedCommandName = 'Get-BackupMenuInvocationFromHistory'
$__extractedScriptPath = $PSCommandPath
$__extractedArgs = @($args)
if ($__extractedArgs -contains '-SelfTest') {
    [pscustomobject]@{
        Function = $__extractedFunctionName
        Command = $__extractedCommandName
        Script = $__extractedScriptPath
        Exists = [bool](Test-Path -LiteralPath $__extractedScriptPath)
        Mode = 'SelfTest'
    } | ConvertTo-Json -Compress
    return
}

function Get-BackupMenuInvocationFromHistory {
    param([Parameter(Mandatory)][string]$Path)

    $historyPath = Get-BackupMenuHistoryPath
    if (-not (Test-Path -LiteralPath $historyPath -PathType Leaf)) {
        return $null
    }

    $targetComparablePath = Get-BackupComparablePath -Path $Path
    $historyLines = @(Get-Content -LiteralPath $historyPath -ErrorAction SilentlyContinue)

    for ($lineIndex = $historyLines.Count - 1; $lineIndex -ge 0; $lineIndex--) {
        $segments = $historyLines[$lineIndex] -split ';'
        for ($segmentIndex = $segments.Count - 1; $segmentIndex -ge 0; $segmentIndex--) {
            $parsedSegment = ConvertFrom-BackupMenuHistorySegment -Segment $segments[$segmentIndex]
            if (-not $parsedSegment) {
                continue
            }

            if ((Get-BackupComparablePath -Path $parsedSegment.Path) -ne $targetComparablePath) {
                continue
            }

            Register-BackupMenuInvocation -Path $parsedSegment.Path -FunctionName $parsedSegment.FunctionName
            return [pscustomobject]@{
                Path = $parsedSegment.Path
                FunctionName = $parsedSegment.FunctionName
                Layer = $parsedSegment.Layer
                LegacySharedRepo = $parsedSegment.LegacySharedRepo
                SchemaVersion = $parsedSegment.SchemaVersion
                Timestamp = "history-line-$($lineIndex + 1)"
                Source = 'history'
            }
        }
    }

    return $null
}

& $__extractedCommandName @__extractedArgs