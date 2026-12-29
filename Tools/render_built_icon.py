import sys
from Foundation import NSBitmapImageRep

try:
    from AppKit import NSImage
except Exception as e:
    print("no AppKit bridge:", e)
    sys.exit(2)

src = "/tmp/footycompare-dd/Build/Products/Debug/FootyComparePro.app/Contents/Resources/AppIcon.icns"
out = "/tmp/footy_built_icon.png"

img = NSImage.alloc().initWithContentsOfFile_(src)
if img is None:
    print("could not load icon")
    sys.exit(1)

print("loaded icon", img is not None, "size", img.size())

rep = img.representationUsingType_properties_(NSBitmapImageRep, None)
if rep is None:
    print("no bitmap rep")
    sys.exit(1)
written = rep.writeToFile_(out)
print("wrote", out, "ok" if written else "failed")
