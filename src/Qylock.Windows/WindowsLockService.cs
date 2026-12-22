using System.Runtime.InteropServices;
namespace Qylock.Windows;
public static class WindowsLockService {
 [DllImport("user32.dll",SetLastError=true)][return:MarshalAs(UnmanagedType.Bool)] static extern bool LockWorkStation();
 public static void Lock(){if(!OperatingSystem.IsWindows())throw new PlatformNotSupportedException();if(!LockWorkStation())throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());}
}