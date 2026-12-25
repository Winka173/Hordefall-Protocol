// hide.exe PROGRAM ARGS... : runs a program on a desktop of its own, so its
// windows are drawn but never seen and never take the focus. Output, exit code
// and the environment pass through; the program ends when this one is ended.
using System;using System.Text;using System.Runtime.InteropServices;
class Hide{
 [StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)]struct SI{public int cb;public string a;public string desktop;public string title;public int x,y,w,h,cx,cy,fill,flags;public short show,c2;public IntPtr r2,i,o,e;}
 [StructLayout(LayoutKind.Sequential)]struct PI{public IntPtr p,t;public int pid,tid;}
 [StructLayout(LayoutKind.Sequential)]struct LIM{public long a,b;public uint flags;public UIntPtr c,d;public uint e;public UIntPtr f;public uint g,h;public ulong i1,i2,i3,i4,i5,i6;public UIntPtr j,k,l,m;}
 [DllImport("user32.dll",CharSet=CharSet.Unicode,SetLastError=true)]static extern IntPtr CreateDesktop(string n,IntPtr d,IntPtr m,int f,uint a,IntPtr s);
 [DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)]static extern bool CreateProcess(string app,StringBuilder cmd,IntPtr a,IntPtr b,bool inherit,uint flags,IntPtr env,string dir,ref SI si,out PI pi);
 [DllImport("kernel32.dll")]static extern IntPtr GetStdHandle(int n);
 [DllImport("kernel32.dll")]static extern bool SetHandleInformation(IntPtr h,uint m,uint f);
 [DllImport("kernel32.dll")]static extern uint WaitForSingleObject(IntPtr h,uint ms);
 [DllImport("kernel32.dll")]static extern bool GetExitCodeProcess(IntPtr h,out int c);
 [DllImport("kernel32.dll")]static extern uint ResumeThread(IntPtr h);
 [DllImport("kernel32.dll")]static extern IntPtr CreateJobObject(IntPtr a,string n);
 [DllImport("kernel32.dll")]static extern bool SetInformationJobObject(IntPtr j,int c,ref LIM l,int n);
 [DllImport("kernel32.dll")]static extern bool AssignProcessToJobObject(IntPtr j,IntPtr p);
 static string Q(string s){
  if(s.Length>0&&s.IndexOfAny(new[]{' ','\t','"'})<0)return s;
  var b=new StringBuilder("\"");int n=0;
  foreach(char c in s){if(c=='\\'){n++;continue;}if(c=='"'){b.Append('\\',n*2+1);}else b.Append('\\',n);n=0;b.Append(c);}
  return b.Append('\\',n*2).Append('"').ToString();}
 static int Main(string[] a){
  IntPtr d=CreateDesktop("rotgun_qa",IntPtr.Zero,IntPtr.Zero,0,0x10000000,IntPtr.Zero);
  if(d==IntPtr.Zero){Console.Error.WriteLine("hide: no desktop "+Marshal.GetLastWin32Error());return 125;}
  var cmd=new StringBuilder();foreach(var s in a){if(cmd.Length>0)cmd.Append(' ');cmd.Append(Q(s));}
  var si=new SI();si.cb=Marshal.SizeOf(si);si.desktop="WinSta0\\rotgun_qa";si.flags=0x100;
  si.i=GetStdHandle(-10);si.o=GetStdHandle(-11);si.e=GetStdHandle(-12);
  foreach(var h in new[]{si.i,si.o,si.e})SetHandleInformation(h,1,1);
  IntPtr job=CreateJobObject(IntPtr.Zero,null);var l=new LIM();l.flags=0x2000;SetInformationJobObject(job,9,ref l,Marshal.SizeOf(l));
  PI pi;
  // Below normal priority: whoever works at the machine comes first.
  if(!CreateProcess(null,cmd,IntPtr.Zero,IntPtr.Zero,true,0x4004,IntPtr.Zero,null,ref si,out pi)){Console.Error.WriteLine("hide: cannot start "+Marshal.GetLastWin32Error());return 126;}
  AssignProcessToJobObject(job,pi.p);ResumeThread(pi.t);WaitForSingleObject(pi.p,0xffffffff);
  int code;GetExitCodeProcess(pi.p,out code);return code;}
}
