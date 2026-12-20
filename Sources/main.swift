import Cocoa
import WebKit
class Controller: NSObject, NSApplicationDelegate, WKScriptMessageHandler, WKUIDelegate {
 var modelJob:Task<Void,Never>?
 @MainActor func aiRequest(_ text:String,_ id:String,_ mode:String){
 modelJob?.cancel()
 guard text.count<=5000,let request=Int(id) else{return}
 modelJob=Task { [weak self] in
 var payload=""
 do {
  let result=try await answer41(text,mode:mode)
  payload=Data(result.utf8).base64EncodedString()
 } catch {}
 guard !Task.isCancelled else{return}
 _ = try? await self?.web.evaluateJavaScript("aiResult(\(request),'\(payload)')")
 }
 }
 var window:NSWindow!
 var web:WKWebView!
 let dir=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("DongTienLocal")
 func applicationDidFinishLaunching(_ notification: Notification){
 let config=WKWebViewConfiguration()
 config.userContentController.add(self,name:"local")
 web=WKWebView(frame:.zero,configuration:config)
 web.uiDelegate=self
 window=NSWindow(contentRect:NSRect(x:0,y:0,width:1150,height:810),styleMask:[.titled,.closable,.resizable,.miniaturizable],backing:.buffered,defer:false)
 window.title="HD・Money"
 window.minSize=NSSize(width:750,height:560)
 window.contentView=web
 window.center()
 window.makeKeyAndOrderFront(nil)
 NSApp.activate(ignoringOtherApps:true)
 let url=Bundle.main.url(forResource:"index",withExtension:"html")!
 web.loadFileURL(url,allowingReadAccessTo:url)
 }
 func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool {true}
 func userContentController(_ u:WKUserContentController,didReceive m:WKScriptMessage){
 guard m.frameInfo.isMainFrame, m.frameInfo.request.url?.isFileURL == true, let a=m.body as? [String:String],let cmd=a["cmd"] else{return}
 let file=dir.appendingPathComponent("data.json")
 let viewFile=dir.appendingPathComponent("last-view.json")
 do{
 switch cmd{
 case "aiStop":modelJob?.cancel()
 case "ai","chat":aiRequest(a["value"] ?? "",a["name"] ?? "",cmd)
 case "load":
 let data=FileManager.default.fileExists(atPath:file.path) ? try Data(contentsOf:file) : Data("[]".utf8)
 let view=(try? Data(contentsOf:viewFile))?.base64EncodedString() ?? ""
 web.evaluateJavaScript("receive('\(data.base64EncodedString())','\(view)')")
 case "view":
 guard let view=a["value"] else{return}
 try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
 try Data(view.utf8).write(to:viewFile,options:.atomic)
 case "save":
 try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
 try Data(a["value"]!.utf8).write(to:file,options:.atomic)
 web.evaluateJavaScript("saved()")
 case "export":
 let panel=NSSavePanel()
 panel.nameFieldStringValue=a["name"]!
 if panel.runModal() == .OK,let url=panel.url {try Data(a["value"]!.utf8).write(to:url,options:.atomic)}
 case "import":
 let p=NSOpenPanel()
 p.allowedContentTypes=[.json]
 if p.runModal() == .OK,let url=p.url {let d=try Data(contentsOf:url);web.evaluateJavaScript("restore64('\(d.base64EncodedString())')")}
 default:break
 }
 }catch{web.evaluateJavaScript("failed('\(cmd)')")}
 }
}
let app=NSApplication.shared
let controller=Controller()
app.delegate=controller
app.setActivationPolicy(.regular)
let menu=NSMenu()
func submenu(_ title:String,_ commands:[(String,String,String)]){
 let item=menu.addItem(withTitle:title,action:nil,keyEquivalent:"")
 let sub=NSMenu(title:title)
 item.submenu=sub
 for (label,selector,key) in commands{sub.addItem(withTitle:label,action:NSSelectorFromString(selector),keyEquivalent:key)}
}
submenu("HD・Money",[("Thoát","terminate:","q")])
submenu("Sửa",[("Hoàn tác","undo:","z"),("Cắt","cut:","x"),("Sao chép","copy:","c"),("Dán","paste:","v"),("Chọn tất cả","selectAll:","a")])
app.mainMenu=menu
app.run()
