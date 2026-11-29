import Foundation

/// Links a reference to the YouVersion Bible app / bible.com, e.g.
/// https://bible.com/bible/12/ISA.3.1.ASV (12 = YouVersion's id for the ASV).
enum BibleLink {
    static let youVersionASVID = 12

    /// USFM book codes, index + 1 = book id. Same order as `Books.all`.
    static let usfmCodes: [String] = [
        "GEN", "EXO", "LEV", "NUM", "DEU", "JOS", "JDG", "RUT", "1SA", "2SA",
        "1KI", "2KI", "1CH", "2CH", "EZR", "NEH", "EST", "JOB", "PSA", "PRO",
        "ECC", "SNG", "ISA", "JER", "LAM", "EZK", "DAN", "HOS", "JOL", "AMO",
        "OBA", "JON", "MIC", "NAM", "HAB", "ZEP", "HAG", "ZEC", "MAL",
        "MAT", "MRK", "LUK", "JHN", "ACT", "ROM", "1CO", "2CO", "GAL", "EPH",
        "PHP", "COL", "1TH", "2TH", "1TI", "2TI", "TIT", "PHM", "HEB", "JAS",
        "1PE", "2PE", "1JN", "2JN", "3JN", "JUD", "REV",
    ]

    static func youVersionURL(for reference: Reference) -> URL? {
        guard usfmCodes.indices.contains(reference.book - 1) else { return nil }
        let code = usfmCodes[reference.book - 1]
        return URL(string: "https://bible.com/bible/\(youVersionASVID)/\(code).\(reference.chapter).\(reference.verse).ASV")
    }
}
