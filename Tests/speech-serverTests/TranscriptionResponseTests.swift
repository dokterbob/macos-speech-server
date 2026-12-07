import Foundation
import XCTest

@testable import speech_server

/// OpenAI client libraries (e.g. AIProxySwift, used by MacWhisper) decode `verbose_json` segments
/// with every field non-optional, so a single missing key fails the whole response.
final class TranscriptionResponseTests: XCTestCase {
    func testSegmentEncodesEveryOpenAIField() throws {
        let segment = TranscriptionSegment(
            id: 0,
            seek: 0,
            start: 0.0,
            end: 1.5,
            text: "Hello world.",
            tokens: [],
            temperature: 0.0,
            avgLogprob: -0.1,
            compressionRatio: 1.0,
            noSpeechProb: 0.0
        )

        let data = try JSONEncoder().encode(segment)
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])

        let requiredKeys = [
            "id", "seek", "start", "end", "text", "tokens", "temperature", "avg_logprob", "compression_ratio",
            "no_speech_prob",
        ]
        for key in requiredKeys {
            XCTAssertNotNil(object[key], "segment JSON is missing required OpenAI key \"\(key)\"")
        }
        XCTAssertNotNil(object["tokens"] as? [Any], "tokens must be a JSON array")
    }
}
