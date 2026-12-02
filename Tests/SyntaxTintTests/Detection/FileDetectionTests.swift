import SyntaxTint
import Testing

struct FileDetectionTests {
    @Test(arguments: [
        ("main.swift", "swift"), ("App.TSX", "typescript"), ("index.d.ts", "typescript"), ("lib.rs", "rust"),
        ("Makefile", "makefile"), ("Dockerfile", "dockerfile"), ("Dockerfile.dev", "dockerfile"), (".env.local", "dotenv"),
        (".env", "dotenv"), ("Gemfile", "ruby"), ("Package.resolved", "json"), ("Cargo.lock", "toml"), ("Info.plist", "xml"),
        ("Sources/App/view.vue", "html"), ("build.gradle", "groovy"), (".zshrc", "shell"), ("BUILD.bazel", "python"),
    ])
    func fileNameOrExtension(fileName: String, languageID: String) {
        #expect(SyntaxLanguage.forFile(named: fileName)?.id == languageID)
    }

    @Test(arguments: [
        ("#!/usr/bin/env python3.12", "python"), ("#!/bin/bash -e", "shell"), ("#!/usr/bin/env -S node --flag", "javascript"),
        ("#!/usr/bin/env FOO=1 ruby", "ruby"), ("#! /bin/zsh", "shell"), ("#!/usr/bin/env -S uv run --script", "python"),
    ])
    func interpreterOnTheFirstLine(firstLine: String, languageID: String) {
        #expect(SyntaxLanguage.forFile(named: "script", firstLine: firstLine)?.id == languageID)
    }

    @Test func nameWinsOverTheFirstLine() {
        #expect(SyntaxLanguage.forFile(named: "a.rb", firstLine: "#!/bin/sh")?.id == "ruby")
    }

    @Test func unknownFilesHaveNoLanguage() {
        #expect(SyntaxLanguage.forFile(named: "notes.txt") == nil)
        #expect(SyntaxLanguage.forFile(named: ".gitignore") == nil)
        #expect(SyntaxLanguage.forFile(named: "script", firstLine: "echo hi") == nil)
        #expect(SyntaxLanguage.forFile(named: "script", firstLine: "#!/usr/bin/env") == nil)
    }
}
