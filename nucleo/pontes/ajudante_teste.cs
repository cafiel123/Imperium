// Programa de apoio do teste da ponte de processos (teste_processo.st), 25/12/2026.
// O teste compila este arquivo uma vez (PowerShell Add-Type, sem Python) em %LOCALAPPDATA%\imperium_trabalho\imperium_S\ajudante_teste.exe.
// Uso: ajudante_teste <modo> [argumentos]. Saida em UTF-8 sem BOM, linhas com LF.
using System; using System.IO; using System.Text; using System.Threading; using System.Diagnostics; using System.Runtime.InteropServices;
public static class Ajudante {
    [DllImport("kernel32.dll")] static extern IntPtr GetConsoleWindow();
    static Stream sai = Console.OpenStandardOutput();
    static Stream err = Console.OpenStandardError();
    static void Out(string t) { byte[] b = new UTF8Encoding(false).GetBytes(t + "\n"); sai.Write(b, 0, b.Length); sai.Flush(); }
    static void Err(string t) { byte[] b = new UTF8Encoding(false).GetBytes(t + "\n"); err.Write(b, 0, b.Length); err.Flush(); }
    public static int Main(string[] a) {
        string modo = a.Length > 0 ? a[0] : "";
        switch (modo) {
            case "texto": Out("ação é ç ü ñ Ø 漢字 🙂"); Out(a.Length > 1 ? a[1] : ""); return 0;
            case "hex":
                for (int i = 1; i < a.Length; i++) { var sb = new StringBuilder(); foreach (byte x in Encoding.UTF8.GetBytes(a[i])) sb.Append(x.ToString("x2")); Out(sb.ToString()); }
                return 0;
            case "sai": return int.Parse(a[1]);
            case "outerr": Out("para out"); Err("para err"); return 0;
            case "copia": Console.OpenStandardInput().CopyTo(sai); sai.Flush(); return 0;
            case "conta": { var m = new MemoryStream(); Console.OpenStandardInput().CopyTo(m); Out(Encoding.UTF8.GetString(m.ToArray()).Length.ToString()); return 0; }
            case "grande":
                for (int i = 0; i < 2048; i++) { Out(i.ToString("D5") + new string('x', 94)); if (i % 2 == 0) Err(new string('e', 99)); }
                return 0;
            case "dorme": Thread.Sleep(int.Parse(a[1]) * 1000); if (a.Length > 2) Out(a[2]); return 0;
            case "pid": Out(Process.GetCurrentProcess().Id.ToString()); Thread.Sleep(60000); return 0;
            case "janela": Out(GetConsoleWindow().ToInt64().ToString()); return 0;
            case "cwd": Out(Environment.CurrentDirectory); return 0;
            case "env": Out(Environment.GetEnvironmentVariable(a[1]) ?? ""); Out(Environment.GetEnvironmentVariable("PATH") != null ? "True" : "False"); return 0;
            case "conta12": for (int i = 0; i < 12; i++) Out(i.ToString()); return 0;
            case "linhas": { int n = int.Parse(a[1]); for (int i = 0; i < n; i++) Out(i.ToString("D6") + new string('y', 94)); return 0; }
            case "soerro": Err(new string('e', int.Parse(a[1]))); return 0;
            default: Err("modo desconhecido: " + modo); return 2;
        }
    }
}
