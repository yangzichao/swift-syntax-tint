import SyntaxTint

extension LanguageSample {
    static let appleSamples: [Self] = [
        Self(
            language: .swift,
            source: """
                import SwiftUI
                @MainActor struct Card: View {
                    let title = "Hi" // c
                    var body: some View { Text(title).padding(8) }
                }
                """,
            expected: [
                "keyword import",
                "type SwiftUI",
                "attribute @MainActor",
                "keyword struct",
                "type Card",
                "type View",
                "keyword let",
                "string \"Hi\"",
                "comment // c",
                "keyword var",
                "keyword some",
                "type View",
                "type Text",
                "function padding",
                "number 8",
            ]),
        Self(
            language: .objectiveC,
            source: """
                #import <Foundation/Foundation.h>
                #define MAX_LEN 8
                @interface Card : NSObject
                @property (nonatomic, copy) NSString *title;
                - (void)show { NSLog(@"%@", self.title); return YES; }
                @end
                """,
            expected: [
                "attribute #import",
                "string <Foundation/Foundation.h>",
                "attribute #define",
                "literal MAX_LEN",
                "number 8",
                "keyword @interface",
                "type Card",
                "type NSObject",
                "keyword @property",
                "keyword nonatomic",
                "keyword copy",
                "type NSString",
                "type void",
                "function NSLog",
                "string @\"%@\"",
                "literal self",
                "keyword return",
                "literal YES",
                "keyword @end",
            ]),
    ]
}
