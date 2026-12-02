import SyntaxTint
import Testing

struct CodeBlockDetectionTests {
    @Test(arguments: [
        ("swift", "swift"), ("JS", "javascript"), ("tsx title=\"a.tsx\"", "typescript"), ("{.python}", "python"),
        ("py {linenos}", "python"), ("rs", "rust"), ("c++", "cpp"), ("objc", "objectivec"), ("console", "shell"),
        ("yml", "yaml"), ("protobuf", "protobuf"), ("golang", "go"), ("  sh  ", "shell"), ("c#", "csharp"), ("ts,ignore", "typescript"),
    ])
    func infoStringNamesALanguage(info: String, languageID: String) {
        #expect(SyntaxLanguage.forCodeBlock(info: info)?.id == languageID)
    }

    @Test func unknownOrEmptyInfoHasNoLanguage() {
        #expect(SyntaxLanguage.forCodeBlock(info: "") == nil)
        #expect(SyntaxLanguage.forCodeBlock(info: "text") == nil)
        #expect(SyntaxLanguage.forCodeBlock(info: "mermaid") == nil)
    }
}
