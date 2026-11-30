// Register SF Mono and the Nerd Font symbols with macOS for this user.
// Copying a font into ~/Library/Fonts is not enough on its own: apps did not see it until this ran.
import AppKit
import CoreText
let dir = URL(fileURLWithPath: NSHomeDirectory() + "/Library/Fonts")
let urls = ((try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? [])
  .filter { $0.lastPathComponent.hasPrefix("SF-Mono") || $0.lastPathComponent.hasPrefix("SymbolsNerdFont") }
var errs: Unmanaged<CFArray>?
_ = CTFontManagerRegisterFontsForURLs(urls as CFArray, .user, &errs)
let fams = NSFontManager.shared.availableFontFamilies.filter { $0 == "SF Mono" || $0.hasPrefix("Symbols Nerd Font") }
print("fonts registered: \(fams.joined(separator: ", "))")
