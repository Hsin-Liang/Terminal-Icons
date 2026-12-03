function Import-CliXmlWithRetry {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [int]$RetryCount = 5
    )

    for ($attempt = 1; $attempt -le $RetryCount; $attempt++) {
        try {
            return Import-Clixml -LiteralPath $Path -ErrorAction Stop
        } catch [IO.IOException] {
            if ($attempt -eq $RetryCount) {
                throw
            }

            Start-Sleep -Milliseconds (50 * $attempt)
        }
    }
}
