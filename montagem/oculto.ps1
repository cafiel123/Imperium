# oculto.ps1 - inicia um programa numa area de trabalho invisivel do Windows: nenhuma janela aparece na tela
# nem na barra de tarefas. Motivo (25/12/2026): o -headless do Squeak.exe nao esconde a janela do Cuis.
# Uso:   . "$PSScriptRoot\oculto.ps1"
#        $r = Start-Oculto -Programa <exe> -Argumentos '<linha de argumentos>' -Pasta <dir>   # $r.Id = pid
#        $codigo = Wait-Oculto $r -Segundos 500     # codigo de saida; $null se o tempo esgotou (processo segue vivo)
# Sem acento neste arquivo de proposito (PowerShell 5.1 le .ps1 sem BOM como ANSI).
$script:OcultoDll = Join-Path $env:LOCALAPPDATA 'imperium_trabalho\imperium_oculto_v1.dll'
if (-not ('Imperium.Oculto' -as [type])) {
    if (-not (Test-Path $script:OcultoDll)) {
        $fonte = @'
using System; using System.Runtime.InteropServices; using System.Text;
namespace Imperium {
 public static class Oculto {
  [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)] struct STARTUPINFO { public int cb; public string lpReserved; public string lpDesktop; public string lpTitle; public int dwX, dwY, dwXSize, dwYSize, dwXCountChars, dwYCountChars, dwFillAttribute, dwFlags; public short wShowWindow, cbReserved2; public IntPtr lpReserved2, hStdInput, hStdOutput, hStdError; }
  [StructLayout(LayoutKind.Sequential)] struct PROCESS_INFORMATION { public IntPtr hProcess, hThread; public int dwProcessId, dwThreadId; }
  [DllImport("user32.dll", CharSet=CharSet.Unicode, SetLastError=true)] static extern IntPtr CreateDesktop(string nome, IntPtr dev, IntPtr modo, int flags, uint acesso, IntPtr sa);
  [DllImport("user32.dll", SetLastError=true)] static extern uint WaitForInputIdle(IntPtr h, uint ms);
  [DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true)] static extern bool CreateProcess(string app, StringBuilder cmd, IntPtr pa, IntPtr ta, bool herda, uint flags, IntPtr amb, string pasta, ref STARTUPINFO si, out PROCESS_INFORMATION pi);
  [DllImport("kernel32.dll")] static extern uint WaitForSingleObject(IntPtr h, uint ms);
  [DllImport("kernel32.dll")] static extern bool GetExitCodeProcess(IntPtr h, out uint codigo);
  [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
  static IntPtr area = IntPtr.Zero;
  // devolve { pid, handle do processo }. O handle da area fica aberto enquanto o lancador viver.
  public static long[] Inicia(string exe, string args, string pasta) {
   if (area == IntPtr.Zero) area = CreateDesktop("ImperiumOculto", IntPtr.Zero, IntPtr.Zero, 0, 0x10000000, IntPtr.Zero);
   if (area == IntPtr.Zero) throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
   STARTUPINFO si = new STARTUPINFO(); si.cb = Marshal.SizeOf(typeof(STARTUPINFO)); si.lpDesktop = "WinSta0\\ImperiumOculto";
   PROCESS_INFORMATION pi;
   StringBuilder cmd = new StringBuilder("\"" + exe + "\" " + args);
   if (!CreateProcess(null, cmd, IntPtr.Zero, IntPtr.Zero, false, 0, IntPtr.Zero, pasta, ref si, out pi)) throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
   CloseHandle(pi.hThread);
   WaitForInputIdle(pi.hProcess, 15000);   // o processo ja se ligou a area: ela continua viva mesmo se o lancador sair
   return new long[] { pi.dwProcessId, pi.hProcess.ToInt64() };
  }
  // codigo de saida, ou -1 se o tempo esgotou
  public static long Espera(long h, int ms) { IntPtr p = new IntPtr(h); if (WaitForSingleObject(p, (uint)ms) != 0) return -1; uint c; GetExitCodeProcess(p, out c); CloseHandle(p); return c; }
 }
}
'@
        New-Item -ItemType Directory -Force (Split-Path $script:OcultoDll) | Out-Null
        Add-Type -TypeDefinition $fonte -OutputAssembly $script:OcultoDll
    }
    Add-Type -Path $script:OcultoDll
}
function Start-Oculto {
    param([Parameter(Mandatory)][string]$Programa, [string]$Argumentos = '', [string]$Pasta = (Get-Location).Path)
    $r = [Imperium.Oculto]::Inicia($Programa, $Argumentos, $Pasta)
    [pscustomobject]@{ Id = [int]$r[0]; Handle = $r[1] }
}
function Wait-Oculto {
    param([Parameter(Mandatory, Position = 0)]$Processo, [int]$Segundos = 500)
    $c = [Imperium.Oculto]::Espera($Processo.Handle, $Segundos * 1000)
    if ($c -lt 0) { $null } else { [int]$c }
}
