// © 2025–2026 John Gary Pusey (see LICENSE.md)

public import Foundation

internal import XestiXML

private import XestiArchive
private import XestiTools

/// A parser for MusicXML documents.
public struct MXLParser {

    // MARK: Public Initializers

    /// Creates a new MusicXML parser.
    public init() {
    }
}

// MARK: -

extension MXLParser {

    // MARK: Public Instance Methods

    /// Parses a MusicXML document from the provided data.
    ///
    /// - Parameter data:        The data to parse.
    /// - Parameter compressed:  A Boolean value indicating whether the data is in compressed (`.mxl`) format.
    ///
    /// - Returns:  The ``MXLDocument`` parsed from the provided data, together
    ///             with any ``MXLParser/Diagnostic`` the parse produced. The
    ///             diagnostics are empty for a document with nothing worth
    ///             reporting.
    ///
    /// - Throws:   ``MXLParser/Error`` if the data cannot be parsed.
    public func parse(_ data: Data,
                      compressed: Bool) throws(Error) -> (MXLDocument, [Diagnostic]) {
        if compressed {
            let arcFile = try Self._unzip(data)

            let (rootData, repair) = try Self._readScoreData(from: arcFile)
            let (document, diagnostics) = try Self._parse(rootData)

            return (document, (repair.map { [$0] } ?? []) + diagnostics)
        }

        return try Self._parse(data)
    }

    // MARK: Internal Type Aliases

    internal typealias BaseNode   = XestiXML.XMLNode<MXLElementName, MXLAttributeName>
    internal typealias BaseParser = XestiXML.XMLParser<MXLElementName, MXLAttributeName>

    // MARK: Internal Type Properties

    internal static let validMediaTypes = [MXLContainer.Rootfile.uncompressedMediaType,
                                           MXLContainer.Rootfile.oldUncompressedMediaType]

    // MARK: Private Type Properties

    private static let containerFileName     = "container.xml"
    private static let macInfoDirectoryName  = "__MACOSX"
    private static let metaInfoDirectoryName = "META-INF"
    private static let scoreFileExtensions   = ["musicxml", "xml"]

    // MARK: Private Type Methods

    //
    // The path components of every file under `directory` that looks like a
    // score by its name.
    //
    private static func _findScores(in directory: FileWrapper,
                                    at path: [String] = []) -> [[String]] {
        (directory.fileWrappers ?? [:]).flatMap { name, file -> [[String]] in
            guard !name.hasPrefix("."),
                  name != macInfoDirectoryName,
                  name != metaInfoDirectoryName
            else { return [] }

            if file.isDirectory {
                return _findScores(in: file, at: path + [name])
            }

            let fileExtension = (name as NSString).pathExtension.lowercased()

            return scoreFileExtensions.contains(fileExtension) ? [path + [name]] : []
        }
    }

    private static func _parse(_ data: Data) throws(Error) -> (MXLDocument, [Diagnostic]) {
        do {
            return try parse(data)
        } catch let error as BaseParser.Error {
            throw Error.parseFailure(error)
        } catch let error as Node.Error {
            throw Error.parseFailure(error)
        } catch {
            throw Error.parseFailure(error as NSError)
        }
    }

    private static func _parseContainer(_ data: Data) throws(Error) -> MXLContainer {
        do {
            return try parseContainer(data)
        } catch let error as BaseParser.Error {
            throw Error.parseFailure(error)
        } catch let error as Node.Error {
            throw Error.parseFailure(error)
        } catch {
            throw Error.parseFailure(error as NSError)
        }
    }

    private static func _readContainerData(from file: FileWrapper) throws(Error) -> Data {
        try _readFile([metaInfoDirectoryName, containerFileName],
                      in: file)
    }

    private static func _readFile(_ path: [String],
                                  in file: FileWrapper) throws(Error) -> Data {
        do {
            return try file.findFile(path).contentsOfRegularFile()
        } catch {
            throw Error.parseFailure(error as NSError)
        }
    }

    private static func _readRootData(from file: FileWrapper,
                                      in container: MXLContainer) throws(Error) -> Data {
        guard let rootFile = container.rootfiles.first
        else { throw MXLParser.Error.noRootFileFound }

        let mediaType = rootFile.mediaType ?? MXLContainer.Rootfile.defaultMediaType

        guard Self.validMediaTypes.contains(mediaType)
        else { throw MXLParser.Error.invalidRootFileMediaType(mediaType) }

        return try _readFile(rootFile.fullPath.split(separator: "/").map { String($0) },
                             in: file)
    }

    //
    // The data of the score the container leads to. If it doesn't lead to one,
    // it's the archive's only score, with a diagnostic; an archive with none, or
    // with several, fails as its container did. A container that names a file of
    // another type isn't broken, so it fails too.
    //
    private static func _readScoreData(from file: FileWrapper) throws(Error) -> (Data, Diagnostic?) {
        do {
            return try (_readRootData(from: file,
                                      in: _parseContainer(_readContainerData(from: file))), nil)
        } catch {
            if case .invalidRootFileMediaType = error {
                throw error
            }

            let paths = _findScores(in: file)

            guard let path = paths.first,
                  paths.count == 1
            else { throw error }

            return try (_readFile(path, in: file), .repairedContainer(path.joined(separator: "/")))
        }
    }

    private static func _unzip(_ data: Data) throws(Error) -> FileWrapper {
        do {
            return try data.unzip()
        } catch {
            throw Error.parseFailure(error as NSError)
        }
    }
}

// MARK: - Sendable

extension MXLParser: Sendable {
}
