Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;

[ComImport, Guid("0000000B-0000-0000-C000-000000000046"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IStorage {
 void CreateStream([MarshalAs(UnmanagedType.LPWStr)] string n, uint m, uint r1, uint r2, out IStream s);
 void OpenStream([MarshalAs(UnmanagedType.LPWStr)] string n, IntPtr r1, uint m, uint r2, out IStream s);
 void CreateStorage([MarshalAs(UnmanagedType.LPWStr)] string n, uint m, uint r1, uint r2, out IStorage s);
 void OpenStorage([MarshalAs(UnmanagedType.LPWStr)] string n, IStorage p, uint m, IntPtr e, uint r, out IStorage s);
 void CopyTo(uint c, IntPtr i, IntPtr e, IStorage d);
 void MoveElementTo([MarshalAs(UnmanagedType.LPWStr)] string n, IStorage d, [MarshalAs(UnmanagedType.LPWStr)] string nn, uint f);
 void Commit(uint f);
 void Revert();
 void EnumElements(uint r1, IntPtr r2, uint r3, out IEnumSTATSTG e);
 void DestroyElement([MarshalAs(UnmanagedType.LPWStr)] string n);
 void RenameElement([MarshalAs(UnmanagedType.LPWStr)] string n, [MarshalAs(UnmanagedType.LPWStr)] string nn);
 void SetElementTimes([MarshalAs(UnmanagedType.LPWStr)] string n, IntPtr c, IntPtr a, IntPtr m);
 void SetClass(ref Guid g);
 void SetStateBits(uint b, uint m);
 void Stat(out STATSTG s, uint f);
}
[ComImport, Guid("0000000D-0000-0000-C000-000000000046"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IEnumSTATSTG {
 [PreserveSig] int Next(uint c, [Out, MarshalAs(UnmanagedType.LPArray, SizeParamIndex=0)] STATSTG[] s, out uint f);
 void Skip(uint c);
 void Reset();
 void Clone(out IEnumSTATSTG e);
}
public static class CompoundStorage {
 [DllImport("ole32.dll", CharSet=CharSet.Unicode, PreserveSig=false)]
 static extern void StgCreateDocfile(string n, uint m, uint r, out IStorage s);
 public static void Create(string file, string[] paths, byte[][] contents) {
  IStorage root; StgCreateDocfile(file,0x1012,0,out root);
  var opened=new Dictionary<string,IStorage>(); opened[""]=root;
  var releases=new List<object>(); releases.Add(root);
  try {
   for(int k=0;k<paths.Length;k++) {
    var parts=paths[k].Split('/'); IStorage parent=root; string prefix="";
    for(int i=0;i<parts.Length-1;i++) {
     prefix+=(prefix.Length==0?"":"/")+parts[i]; IStorage next;
     if(!opened.TryGetValue(prefix,out next)) { parent.CreateStorage(parts[i],0x12,0,0,out next); opened[prefix]=next; releases.Add(next); }
     parent=next;
    }
    IStream stream; parent.CreateStream(parts[parts.Length-1],0x1012,0,0,out stream);
    try { stream.Write(contents[k],contents[k].Length,IntPtr.Zero); stream.Commit(0); }
    finally { Marshal.ReleaseComObject(stream); }
   }
   foreach(var pair in opened) pair.Value.Commit(0);
   root.Commit(0);
  } finally { for(int i=releases.Count-1;i>=0;i--) Marshal.ReleaseComObject(releases[i]); }
 }
 [DllImport("ole32.dll", CharSet=CharSet.Unicode, PreserveSig=false)]
 static extern void StgOpenStorage(string n, IStorage p, uint m, IntPtr e, uint r, out IStorage s);
 static void Walk(IStorage s, string prefix, List<string> paths) {
  IEnumSTATSTG en; s.EnumElements(0,IntPtr.Zero,0,out en);
  try { var a=new STATSTG[1]; uint f;
   while(en.Next(1,a,out f)==0 && f==1) {
    string p=prefix+a[0].pwcsName;
    if(a[0].type==2) paths.Add(p);
    else if(a[0].type==1) { IStorage sub; s.OpenStorage(a[0].pwcsName,null,0x10,IntPtr.Zero,0,out sub); try { Walk(sub,p+"/",paths); } finally { Marshal.ReleaseComObject(sub); } }
   }
  } finally { Marshal.ReleaseComObject(en); }
 }
 public static string[] List(string file) {
  IStorage s; StgOpenStorage(file,null,0x20,IntPtr.Zero,0,out s);
  try { var paths=new List<string>(); Walk(s,"",paths); return paths.ToArray(); }
  finally { Marshal.ReleaseComObject(s); }
 }
 static IStorage Parent(IStorage root, string[] path, uint mode, List<object> releases) {
  IStorage p=root;
  for(int i=0;i<path.Length-1;i++) { IStorage next; p.OpenStorage(path[i],null,mode,IntPtr.Zero,0,out next); releases.Add(next); p=next; }
  return p;
 }
 public static byte[] Read(string file, string path) {
  IStorage root; StgOpenStorage(file,null,0x20,IntPtr.Zero,0,out root);
  var releases=new List<object>(); releases.Add(root);
  try { string[] parts=path.Split('/'); IStorage p=Parent(root,parts,0x10,releases); IStream st; p.OpenStream(parts[parts.Length-1],IntPtr.Zero,0x10,0,out st); releases.Add(st);
   STATSTG stat; st.Stat(out stat,1); var data=new byte[checked((int)stat.cbSize)]; st.Read(data,data.Length,IntPtr.Zero); return data;
  } finally { for(int i=releases.Count-1;i>=0;i--) Marshal.ReleaseComObject(releases[i]); }
 }
 public static void Write(string file, string path, byte[] data) {
  IStorage root; StgOpenStorage(file,null,0x12,IntPtr.Zero,0,out root);
  var releases=new List<object>(); releases.Add(root);
  try { string[] parts=path.Split('/'); IStorage p=Parent(root,parts,0x12,releases); IStream st; p.OpenStream(parts[parts.Length-1],IntPtr.Zero,0x12,0,out st); releases.Add(st);
   st.SetSize(data.Length); st.Seek(0,0,IntPtr.Zero); st.Write(data,data.Length,IntPtr.Zero); st.Commit(0); p.Commit(0); root.Commit(0);
  } finally { for(int i=releases.Count-1;i>=0;i--) Marshal.ReleaseComObject(releases[i]); }
 }
}
'@
