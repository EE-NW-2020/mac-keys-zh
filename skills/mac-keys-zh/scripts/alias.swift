import Foundation
let fm = FileManager.default
let app = URL(fileURLWithPath:CommandLine.arguments[1],isDirectory:true)
let alias = URL(fileURLWithPath:CommandLine.arguments[2])
guard !fm.fileExists(atPath:alias.path), fm.fileExists(atPath:app.path) else { exit(2) }
let bookmark = try app.bookmarkData(options:.suitableForBookmarkFile, includingResourceValuesForKeys:nil, relativeTo:nil)
try URL.writeBookmarkData(bookmark,to:alias)
let resolved = try URL(resolvingAliasFileAt:alias,options:[.withoutUI,.withoutMounting])
guard resolved.resolvingSymlinksInPath().path == app.resolvingSymlinksInPath().path else { exit(3) }
