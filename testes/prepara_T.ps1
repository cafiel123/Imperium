# Prepara o apoio dos testes independentes (agente T). Sem acento de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI).
#  1. compila ecoargs.exe (C#, .NET Framework) em %LOCALAPPDATA%\imperium_trabalho\imperium_T: devolve cada argumento em base64 (UTF-8) entre < e >,
#     --linha (a linha de comando crua), --janela (GetConsoleWindow e IsWindowVisible), --neto-espera / --neto-sai (cria um neto ping).
#  2. copia a imagem <Nome> (padrao agente_T) para <Nome>_srv (servidor de teste) e <Nome>_iso (testes que podem travar a VM).
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File prepara_T.ps1
param([string]$Nome = 'agente_T')
$ErrorActionPreference = 'Stop'
$pasta = Join-Path $env:LOCALAPPDATA 'imperium_trabalho\imperium_T'
New-Item -ItemType Directory -Force $pasta | Out-Null
$exe = Join-Path $pasta 'ecoargs.exe'
if (-not (Test-Path $exe)) {
    $fonte = @'
using System; using System.Text; using System.Diagnostics; using System.Runtime.InteropServices; using System.Threading;
public static class EcoArgs {
  [DllImport("kernel32.dll")] static extern IntPtr GetConsoleWindow();
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  static string B(string s) { return Convert.ToBase64String(Encoding.UTF8.GetBytes(s)); }
  public static int Main(string[] a) {
    if (a.Length > 0 && a[0] == "--janela") { IntPtr h = GetConsoleWindow(); Console.Out.Write("janela=" + h.ToInt64() + " visivel=" + (h != IntPtr.Zero && IsWindowVisible(h))); return 0; }
    if (a.Length > 0 && a[0] == "--linha") { Console.Out.Write(B(Environment.CommandLine)); return 0; }
    if (a.Length > 0 && (a[0] == "--neto-espera" || a[0] == "--neto-sai")) {
      ProcessStartInfo i = new ProcessStartInfo("ping.exe", "-n 300 127.0.0.1"); i.UseShellExecute = false; i.CreateNoWindow = true;
      Process p = Process.Start(i);
      Console.Out.WriteLine("filho=" + Process.GetCurrentProcess().Id + " neto=" + p.Id); Console.Out.Flush();
      if (a[0] == "--neto-espera") Thread.Sleep(300000);
      return 0;
    }
    foreach (string s in a) Console.Out.WriteLine("<" + B(s) + ">");
    return a.Length;
  }
}
'@
    Add-Type -TypeDefinition $fonte -OutputType ConsoleApplication -OutputAssembly $exe
}
$img = Join-Path $env:LOCALAPPDATA 'Programs\Cuis\CuisImage'
foreach ($n in @(($Nome + '_srv'), ($Nome + '_iso'))) {
    Copy-Item (Join-Path $img ($Nome + '.image')) (Join-Path $img ($n + '.image')) -Force
    Copy-Item (Join-Path $img ($Nome + '.changes')) (Join-Path $img ($n + '.changes')) -Force
}
"ok ecoargs: $(Test-Path $exe); imagens ${Nome}_srv e ${Nome}_iso copiadas"
