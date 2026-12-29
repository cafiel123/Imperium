// compila (sem rodar) scripts C# contra a API do Revit, com as mesmas referencias e usings do Live.cs. args: arquivos em sequencia (submissoes)
using Microsoft.CodeAnalysis; using Microsoft.CodeAnalysis.CSharp; using Microsoft.CodeAnalysis.CSharp.Scripting; using Microsoft.CodeAnalysis.Scripting;
var rv = @"C:\Program Files\Autodesk\Revit 2025\"; var br = Path.Combine(Environment.GetEnvironmentVariable("IMPERIUM_REVITBRIDGE") ?? "", "bin", "v_det10", "RevitBridge.dll"); // pasta do RevitBridge (variavel IMPERIUM_REVITBRIDGE)
var refs = new List<MetadataReference>(); var rt = Path.GetDirectoryName(typeof(object).Assembly.Location);
foreach (var f in Directory.GetFiles(rt, "*.dll")) { var n = Path.GetFileName(f); if (!(n.StartsWith("System.") || n.StartsWith("netstandard") || n.StartsWith("mscorlib") || n.StartsWith("Microsoft.CSharp") || n.StartsWith("Microsoft.Win32.Primitives"))) continue;
  if (n.StartsWith("System.Private.") && n != "System.Private.CoreLib.dll") continue;
  try { using var fs = File.OpenRead(f); using var pe = new System.Reflection.PortableExecutable.PEReader(fs); if (!pe.HasMetadata) continue; refs.Add(MetadataReference.CreateFromFile(f)); } catch { } }
refs.Add(MetadataReference.CreateFromFile(rv + "RevitAPI.dll")); refs.Add(MetadataReference.CreateFromFile(rv + "RevitAPIUI.dll")); refs.Add(MetadataReference.CreateFromFile(br));
var usings = new[] { "System", "System.IO", "System.Linq", "System.Text", "System.Collections.Generic", "System.Text.Json", "System.Text.Json.Nodes", "System.Text.RegularExpressions", "Autodesk.Revit.DB", "Autodesk.Revit.DB.Structure", "Autodesk.Revit.DB.Architecture", "Autodesk.Revit.DB.Mechanical", "Autodesk.Revit.DB.Electrical", "Autodesk.Revit.DB.Plumbing", "Autodesk.Revit.UI", "Autodesk.Revit.UI.Selection", "RevitBridge" };
var opt = new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, usings: usings, scriptClassName: "Submission", metadataReferenceResolver: null);
var ctx = System.Reflection.Assembly.Load("Microsoft.CodeAnalysis.Scripting") != null;
CSharpCompilation prev = null; int ruim = 0, i = 0;
// tipo dos globais lido por metadados: o Ctx entra como 'globalsType' so em tempo de execucao; aqui a primeira submissao herda os membros por um prefixo
foreach (var a in args) {
  var src = File.ReadAllText(a);
  if (prev == null) src = "public UIApplication uiapp; public UIDocument uidoc; public Document doc; public Autodesk.Revit.ApplicationServices.Application app; public JsonObject args; public Dictionary<string, object> S; void Print(object o) {} double Cm(double ft) => 0; double Ft(double cm) => 0; XYZ P(double x, double y, double z = 0) => null; Element E(long id) => null; List<Element> Sel; FilteredElementCollector Col() => null; List<T> All<T>() where T : Element => null; void SetKey(Element e, string key) {} string KeyOf(Element e) => null; Element ByKey(string key) => null; Dictionary<string, Element> Keys(string prefix = \"\") => null;\n#line 1\n" + src;
  var tree = CSharpSyntaxTree.ParseText(src, new CSharpParseOptions(LanguageVersion.Latest, kind: SourceCodeKind.Script), path: a, encoding: System.Text.Encoding.UTF8);
  var c = CSharpCompilation.CreateScriptCompilation("S" + i++, tree, refs, opt, prev, typeof(object));
  var err = c.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error).ToList();
  Console.WriteLine((err.Count == 0 ? "ok     " : "ERRO   ") + Path.GetFileName(a)); foreach (var d in err.Take(25)) Console.WriteLine("   " + d);
  if (err.Count > 0) { ruim++; if (i == 1) break; } else prev = c; }
return ruim;
