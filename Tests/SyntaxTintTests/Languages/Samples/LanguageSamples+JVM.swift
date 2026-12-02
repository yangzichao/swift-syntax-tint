import SyntaxTint

extension LanguageSample {
    static let jvmSamples: [Self] = [
        Self(
            language: .java,
            source: """
                @Override
                public final class Card extends Base implements Runnable {
                    private static final int MAX = 0x10;
                    public void run() { System.out.println("hi" + 'c'); }
                }
                """,
            expected: [
                "attribute @Override",
                "keyword public",
                "keyword final",
                "keyword class",
                "type Card",
                "keyword extends",
                "type Base",
                "keyword implements",
                "type Runnable",
                "keyword private",
                "keyword static",
                "keyword final",
                "type int",
                "literal MAX",
                "number 0x10",
                "keyword public",
                "type void",
                "function run",
                "type System",
                "function println",
                "string \"hi\"",
                "string \'c\'",
            ]),
        Self(
            language: .kotlin,
            source: """
                @JvmInline value class Id(val raw: Long)
                suspend fun load(id: Id): Card? = repository.find(id) ?: null
                val text = \"\"\"raw $id\"\"\"
                """,
            expected: [
                "attribute @JvmInline",
                "keyword value",
                "keyword class",
                "type Id",
                "keyword val",
                "type Long",
                "keyword suspend",
                "keyword fun",
                "function load",
                "type Id",
                "type Card",
                "function find",
                "literal null",
                "keyword val",
                "string \"\"\"raw $id\"\"\"",
            ]),
        Self(
            language: .scala,
            source: """
                case class Card(title: String) extends Base
                object Cards { def show(card: Card): String = s"Card ${card.title}" }
                """,
            expected: [
                "keyword case",
                "keyword class",
                "type Card",
                "type String",
                "keyword extends",
                "type Base",
                "keyword object",
                "type Cards",
                "keyword def",
                "function show",
                "type Card",
                "type String",
                "string s\"Card ${card.title}\"",
            ]),
        Self(
            language: .groovy,
            source: """
                plugins { id 'java' }
                def greet(String name) { println "Hello ${name}" }
                """,
            expected: [
                "string \'java\'",
                "keyword def",
                "function greet",
                "type String",
                "string \"Hello ${name}\"",
            ]),
    ]
}
