// Fine Font Preview - launcher
// Starts FineFontPreview.ps1 from the same folder with Windows PowerShell,
// without showing a console window. Written in C# 2.0 syntax, and it uses
// only mscorlib and System.dll, so it compiles with the csc.exe of .NET
// Framework 2.0/3.5 as well as 4.x.
//
// Copyright (c) 2026 Fine Soft & Tech. MIT License (see LICENSE.txt).

using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;

[assembly: AssemblyTitle("Fine Font Preview")]
[assembly: AssemblyDescription("Launcher for Fine Font Preview")]
[assembly: AssemblyProduct("Fine Font Preview")]
[assembly: AssemblyCompany("Fine Soft & Tech")]
[assembly: AssemblyCopyright("Copyright (c) 2026 Fine Soft & Tech. MIT License.")]
[assembly: AssemblyVersion("1.0.0.0")]
[assembly: AssemblyFileVersion("1.0.0.0")]

internal static class NativeMethods
{
    // Shows a standard Windows message box without loading System.Windows.Forms
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int MessageBox(IntPtr hWnd, string text, string caption, uint type);
}

internal static class Launcher
{
    private const uint MB_OK = 0x00000000;
    private const uint MB_ICONERROR = 0x00000010;

    private static int Main()
    {
        string folder = Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location);
        string script = Path.Combine(folder, "FineFontPreview.ps1");

        if (!File.Exists(script))
        {
            NativeMethods.MessageBox(IntPtr.Zero,
                "FineFontPreview.ps1 was not found.\r\n\r\nKeep FineFontPreview.exe and FineFontPreview.ps1 in the same folder.",
                "Fine Font Preview", MB_OK | MB_ICONERROR);
            return 1;
        }

        // Environment.SystemDirectory gives the matching PowerShell on 32-bit and 64-bit Windows
        string powershell = Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe");

        ProcessStartInfo info = new ProcessStartInfo();
        info.FileName = powershell;
        info.Arguments = "-NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File \"" + script + "\"";
        info.WorkingDirectory = folder;
        info.UseShellExecute = false;
        info.CreateNoWindow = true;

        try
        {
            Process.Start(info);
            return 0;
        }
        catch (Exception ex)
        {
            NativeMethods.MessageBox(IntPtr.Zero,
                "Could not start Windows PowerShell.\r\n\r\n" + ex.Message,
                "Fine Font Preview", MB_OK | MB_ICONERROR);
            return 1;
        }
    }
}
