function Export-CliXmlAtomic {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [object]$InputObject,

        [Parameter(Mandatory)]
        [string]$Path
    )

    process {
        $temporaryPath = '{0}.{1}.tmp' -f $Path, [guid]::NewGuid().ToString('N')

        try {
            $InputObject | Export-Clixml -LiteralPath $temporaryPath -Force -ErrorAction Stop

            if ($PSVersionTable.PSEdition -eq 'Core') {
                [IO.File]::Move($temporaryPath, $Path, $true)
            } elseif (Test-Path -LiteralPath $Path) {
                [IO.File]::Replace($temporaryPath, $Path, [NullString]::Value)
            } else {
                [IO.File]::Move($temporaryPath, $Path)
            }
        } catch {
            Write-Debug ('Unable to save [{0}]: {1}' -f $Path, $_)
        } finally {
            if (Test-Path -LiteralPath $temporaryPath) {
                Remove-Item -LiteralPath $temporaryPath -Force -ErrorAction SilentlyContinue
            }
        }
    }
}
