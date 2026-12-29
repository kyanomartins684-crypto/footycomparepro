import AppKit
import CoreGraphics
import Foundation

let url = URL(fileURLWithPath: "/tmp/footycompare-dd/Build/Products/Debug/FootyComparePro.app/Contents/Resources/AppIcon.icns")
let img = NSImage(contentsOf: url)
guard let sz = img?.size, sz.width > 0 else {
    print("no image"); exit(1)
}
print("icon size", sz)

let cg = img?.cgImage(forProposedRect: nil, context: nil, hints: nil)
guard let cg = cg else {
    print("no cgimage"); exit(1)
}
let bitmap = NSBitmapImageRep(cgImage: cg)
guard let png = bitmap.representation(using: .png, properties: [:]) else {
    print("no png"); exit(1)
}
try? png.write(to: URL(fileURLWithPath: "/tmp/footy_built_icon.png"))
print("wrote /tmp/footy_built_icon.png")
