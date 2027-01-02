import Foundation

/// ADR-008 structured notice payload (`*.notice.json`).
public struct NoticePayload: Codable, Sendable, Equatable {
    public static let supportedSchemaVersion = 1

    public let schemaVersion: Int
    public let document: NoticePayloadDocument
    public let extractedLicenses: [NoticeExtractedLicense]
    public let boilerplateArgs: NoticeBoilerplateArgs

    public init(
        schemaVersion: Int,
        document: NoticePayloadDocument,
        extractedLicenses: [NoticeExtractedLicense],
        boilerplateArgs: NoticeBoilerplateArgs
    ) {
        self.schemaVersion = schemaVersion
        self.document = document
        self.extractedLicenses = extractedLicenses
        self.boilerplateArgs = boilerplateArgs
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let version = try container.decode(Int.self, forKey: .schemaVersion)
        guard version == Self.supportedSchemaVersion else {
            throw DecodingError.dataCorruptedError(
                forKey: .schemaVersion,
                in: container,
                debugDescription: "unsupported schemaVersion \(version)"
            )
        }
        schemaVersion = version
        document = try container.decode(NoticePayloadDocument.self, forKey: .document)
        extractedLicenses = try container.decode([NoticeExtractedLicense].self, forKey: .extractedLicenses)
        boilerplateArgs = try container.decode(NoticeBoilerplateArgs.self, forKey: .boilerplateArgs)
    }
}

public struct NoticePayloadDocument: Codable, Sendable, Equatable {
    public let titleProductName: String
    public let generatedAt: String
    public let packages: [NoticePackageRecord]
    public let warnings: [String]
    public let company: NoticeCompanyConfig?
}

public struct NoticePackageRecord: Codable, Sendable, Equatable {
    public let name: String
    public let version: String
    public let licenseSpdx: String?
    public let copyright: String?

    enum CodingKeys: String, CodingKey {
        case name
        case version
        case licenseSpdx
        case copyright
    }

    public init(
        name: String,
        version: String,
        licenseSpdx: String? = nil,
        copyright: String? = nil
    ) {
        self.name = name
        self.version = version
        self.licenseSpdx = licenseSpdx
        self.copyright = copyright
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        version = try container.decode(String.self, forKey: .version)
        licenseSpdx = try container.decodeIfPresent(String.self, forKey: .licenseSpdx)
        copyright = try container.decodeIfPresent(String.self, forKey: .copyright)
    }
}

public struct NoticeExtractedLicense: Codable, Sendable, Equatable {
    public let licenseId: String
    public let name: String
    public let extractText: String
}

public struct NoticeBoilerplateArgs: Codable, Sendable, Equatable {
    public let generatorCli: String
    public let generatorVersion: String
}

public struct NoticeCompanyConfig: Codable, Sendable, Equatable {
    public let organization: String?
    public let copyrightHolder: String?
    public let copyrightYear: Int?
    public let sourceDownloadURL: String?
    public let contactEmail: String?

    private enum CodingKeys: String, CodingKey {
        case organization
        case copyrightHolder = "copyright_holder"
        case copyrightYear = "copyright_year"
        case sourceDownloadURL = "source_download_url"
        case contactEmail = "contact_email"
    }
}
