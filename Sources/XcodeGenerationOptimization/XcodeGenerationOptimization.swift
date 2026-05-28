//
//  XcodeGenerationOptimization.swift
//
//  Backend model + planning layer for optimizing generated Xcode projects.
//  Intended for CLI-driven generation, validation, build, test, package, and publish workflows.
//

import Foundation

// MARK: - Root Namespace

public enum XcodeGenerationOptimization {}


// MARK: - Core Namespace Aliases

public extension XcodeGenerationOptimization {
    enum Optimization {}
    enum Generation {}
    enum Suggestion {}
    enum XcodeProject {}
    enum Diagnostic {}
    enum Artifact {}
    enum Command {}
}


// MARK: - Xcode Project Models

public extension XcodeGenerationOptimization.XcodeProject {
    struct Project: Codable, Hashable, Sendable, Identifiable {
        public let id: String
        public let name: String
        public let rootPath: String
        public let kind: Kind
        public let schemes: [Scheme]
        public let targets: [Target]
        public let packageDependencies: [PackageDependency]
        public let settings: Settings

        public init(
            id: String,
            name: String,
            rootPath: String,
            kind: Kind,
            schemes: [Scheme] = [],
            targets: [Target] = [],
            packageDependencies: [PackageDependency] = [],
            settings: Settings = .init()
        ) {
            self.id = id
            self.name = name
            self.rootPath = rootPath
            self.kind = kind
            self.schemes = schemes
            self.targets = targets
            self.packageDependencies = packageDependencies
            self.settings = settings
        }
    }

    enum Kind: String, Codable, Hashable, Sendable, CaseIterable {
        case xcodeproj
        case workspace
        case swiftPackage
        case appBundle
        case unknown
    }

    struct Scheme: Codable, Hashable, Sendable, Identifiable {
        public let id: String
        public let name: String
        public let isShared: Bool

        public init(id: String, name: String, isShared: Bool = true) {
            self.id = id
            self.name = name
            self.isShared = isShared
        }
    }

    struct Target: Codable, Hashable, Sendable, Identifiable {
        public let id: String
        public let name: String
        public let product: Product
        public let platform: Platform

        public init(
            id: String,
            name: String,
            product: Product,
            platform: Platform
        ) {
            self.id = id
            self.name = name
            self.product = product
            self.platform = platform
        }
    }

    enum Product: String, Codable, Hashable, Sendable, CaseIterable {
        case app
        case framework
        case library
        case commandLineTool
        case testBundle
        case extensionBundle
        case unknown
    }

    enum Platform: String, Codable, Hashable, Sendable, CaseIterable {
        case macOS
        case iOS
        case iPadOS
        case tvOS
        case watchOS
        case visionOS
        case unknown
    }

    struct PackageDependency: Codable, Hashable, Sendable, Identifiable {
        public let id: String
        public let name: String
        public let url: String?
        public let requirement: String?

        public init(
            id: String,
            name: String,
            url: String? = nil,
            requirement: String? = nil
        ) {
            self.id = id
            self.name = name
            self.url = url
            self.requirement = requirement
        }
    }

    struct Settings: Codable, Hashable, Sendable {
        public let preferredConfiguration: BuildConfiguration
        public let enableStrictValidation: Bool
        public let enableGeneratedTests: Bool
        public let enableStorePublishing: Bool

        public init(
            preferredConfiguration: BuildConfiguration = .debug,
            enableStrictValidation: Bool = true,
            enableGeneratedTests: Bool = true,
            enableStorePublishing: Bool = false
        ) {
            self.preferredConfiguration = preferredConfiguration
            self.enableStrictValidation = enableStrictValidation
            self.enableGeneratedTests = enableGeneratedTests
            self.enableStorePublishing = enableStorePublishing
        }
    }

    enum BuildConfiguration: String, Codable, Hashable, Sendable, CaseIterable {
        case debug
        case release
    }
}


// MARK: - Generation Models

public extension XcodeGenerationOptimization.Generation {
    struct Plan: Codable, Hashable, Sendable, Identifiable {
        public let id: String
        public let project: XcodeGenerationOptimization.XcodeProject.Project
        public let profile: Profile
        public let operations: [Operation]
        public let suggestions: [XcodeGenerationOptimization.Suggestion.Record]
        public let diagnostics: [XcodeGenerationOptimization.Diagnostic.Record]
        public let artifacts: [XcodeGenerationOptimization.Artifact.Record]
        public let commands: [XcodeGenerationOptimization.Command.Record]

        public init(
            id: String,
            project: XcodeGenerationOptimization.XcodeProject.Project,
            profile: Profile,
            operations: [Operation],
            suggestions: [XcodeGenerationOptimization.Suggestion.Record] = [],
            diagnostics: [XcodeGenerationOptimization.Diagnostic.Record] = [],
            artifacts: [XcodeGenerationOptimization.Artifact.Record] = [],
            commands: [XcodeGenerationOptimization.Command.Record] = []
        ) {
            self.id = id
            self.project = project
            self.profile = profile
            self.operations = operations
            self.suggestions = suggestions
            self.diagnostics = diagnostics
            self.artifacts = artifacts
            self.commands = commands
        }
    }

    struct Profile: Codable, Hashable, Sendable {
        public let mode: Mode
        public let platform: XcodeGenerationOptimization.XcodeProject.Platform
        public let distribution: Distribution
        public let includeTests: Bool
        public let includePackageValidation: Bool
        public let includeSigningValidation: Bool

        public init(
            mode: Mode = .development,
            platform: XcodeGenerationOptimization.XcodeProject.Platform = .macOS,
            distribution: Distribution = .local,
            includeTests: Bool = true,
            includePackageValidation: Bool = true,
            includeSigningValidation: Bool = false
        ) {
            self.mode = mode
            self.platform = platform
            self.distribution = distribution
            self.includeTests = includeTests
            self.includePackageValidation = includePackageValidation
            self.includeSigningValidation = includeSigningValidation
        }
    }

    enum Mode: String, Codable, Hashable, Sendable, CaseIterable {
        case development
        case production
        case audit
        case repair
    }

    enum Distribution: String, Codable, Hashable, Sendable, CaseIterable {
        case local
        case signed
        case store
    }

    enum Operation: String, Codable, Hashable, Sendable, CaseIterable {
        case scan
        case index
        case classify
        case optimize
        case suggest
        case generate
        case validate
        case build
        case test
        case package
        case publish
        case report
    }

    struct Result: Codable, Hashable, Sendable, Identifiable {
        public let id: String
        public let planID: String
        public let succeeded: Bool
        public let startedAt: Date
        public let finishedAt: Date
        public let messages: [String]
        public let diagnostics: [XcodeGenerationOptimization.Diagnostic.Record]

        public init(
            id: String,
            planID: String,
            succeeded: Bool,
            startedAt: Date,
            finishedAt: Date,
            messages: [String] = [],
            diagnostics: [XcodeGenerationOptimization.Diagnostic.Record] = []
        ) {
            self.id = id
            self.planID = planID
            self.succeeded = succeeded
            self.startedAt = startedAt
            self.finishedAt = finishedAt
            self.messages = messages
            self.diagnostics = diagnostics
        }
    }
}


// MARK: - Suggestion Models

public extension XcodeGenerationOptimization.Suggestion {
    struct Record: Codable, Hashable, Sendable, Identifiable {
        public let id: String
        public let title: String
        public let summary: String
        public let expectedImpact: String
        public let category: Category
        public let priority: Priority
        public let confidence: Confidence
        public let affectedPaths: [String]
        public let suggestedOperations: [XcodeGenerationOptimization.Generation.Operation]

        public init(
            id: String,
            title: String,
            summary: String,
            expectedImpact: String,
            category: Category,
            priority: Priority,
            confidence: Confidence = .medium,
            affectedPaths: [String] = [],
            suggestedOperations: [XcodeGenerationOptimization.Generation.Operation] = []
        ) {
            self.id = id
            self.title = title
            self.summary = summary
            self.expectedImpact = expectedImpact
            self.category = category
            self.priority = priority
            self.confidence = confidence
            self.affectedPaths = affectedPaths
            self.suggestedOperations = suggestedOperations
        }
    }

    enum Category: String, Codable, Hashable, Sendable, CaseIterable {
        case project
        case package
        case generation
        case indexing
        case validation
        case build
        case test
        case signing
        case packaging
        case publishing
        case performance
        case organization
        case deduplication
    }

    enum Priority: Int, Codable, Hashable, Sendable, CaseIterable, Comparable {
        case low = 1
        case medium = 2
        case high = 3
        case critical = 4

        public static func < (lhs: Priority, rhs: Priority) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    enum Confidence: String, Codable, Hashable, Sendable, CaseIterable {
        case low
        case medium
        case high
    }
}


// MARK: - Diagnostic Models

public extension XcodeGenerationOptimization.Diagnostic {
    struct Record: Codable, Hashable, Sendable, Identifiable {
        public let id: String
        public let message: String
        public let severity: Severity
        public let category: Category
        public let path: String?
        public let line: Int?
        public let column: Int?

        public init(
            id: String,
            message: String,
            severity: Severity,
            category: Category,
            path: String? = nil,
            line: Int? = nil,
            column: Int? = nil
        ) {
            self.id = id
            self.message = message
            self.severity = severity
            self.category = category
            self.path = path
            self.line = line
            self.column = column
        }
    }

    enum Severity: String, Codable, Hashable, Sendable, CaseIterable {
        case note
        case warning
        case error
        case fatal
    }

    enum Category: String, Codable, Hashable, Sendable, CaseIterable {
        case fileSystem
        case projectStructure
        case packageManifest
        case duplicateSymbol
        case missingImport
        case ambiguousType
        case invalidSyntax
        case build
        case test
        case signing
        case publishing
    }
}


// MARK: - Artifact Models

public extension XcodeGenerationOptimization.Artifact {
    struct Record: Codable, Hashable, Sendable, Identifiable {
        public let id: String
        public let kind: Kind
        public let path: String
        public let purpose: String

        public init(
            id: String,
            kind: Kind,
            path: String,
            purpose: String
        ) {
            self.id = id
            self.kind = kind
            self.path = path
            self.purpose = purpose
        }
    }

    enum Kind: String, Codable, Hashable, Sendable, CaseIterable {
        case sourceFile
        case generatedFile
        case report
        case log
        case appBundle
        case archive
        case package
        case manifest
        case configuration
    }
}


// MARK: - Command Models

public extension XcodeGenerationOptimization.Command {
    struct Record: Codable, Hashable, Sendable, Identifiable {
        public let id: String
        public let executable: String
        public let arguments: [String]
        public let workingDirectory: String?
        public let purpose: String

        public init(
            id: String,
            executable: String,
            arguments: [String],
            workingDirectory: String? = nil,
            purpose: String
        ) {
            self.id = id
            self.executable = executable
            self.arguments = arguments
            self.workingDirectory = workingDirectory
            self.purpose = purpose
        }

        public var shellPreview: String {
            ([executable] + arguments)
                .map { value in
                    value.contains(" ") ? "\"\(value)\"" : value
                }
                .joined(separator: " ")
        }
    }
}


// MARK: - Optimization Engine

public extension XcodeGenerationOptimization.Optimization {
    actor Engine {
        public init() {}

        public func makePlan(
            for project: XcodeGenerationOptimization.XcodeProject.Project,
            profile: XcodeGenerationOptimization.Generation.Profile = .init()
        ) async -> XcodeGenerationOptimization.Generation.Plan {
            let diagnostics = await diagnose(project)
            let suggestions = await suggest(project: project, diagnostics: diagnostics)
            let operations = makeOperations(profile: profile)
            let commands = makeCommands(project: project, profile: profile)
            let artifacts = makeArtifacts(project: project, profile: profile)

            return XcodeGenerationOptimization.Generation.Plan(
                id: "generation.plan.\(project.id)",
                project: project,
                profile: profile,
                operations: operations,
                suggestions: suggestions.sorted { $0.priority > $1.priority },
                diagnostics: diagnostics,
                artifacts: artifacts,
                commands: commands
            )
        }

        public func executeDryRun(
            plan: XcodeGenerationOptimization.Generation.Plan
        ) async -> XcodeGenerationOptimization.Generation.Result {
            let startedAt = Date()

            let messages = [
                "Prepared plan \(plan.id).",
                "Operations: \(plan.operations.map(\.rawValue).joined(separator: ", ")).",
                "Suggestions: \(plan.suggestions.count).",
                "Diagnostics: \(plan.diagnostics.count).",
                "Commands prepared: \(plan.commands.count)."
            ]

            return XcodeGenerationOptimization.Generation.Result(
                id: "generation.result.\(UUID().uuidString)",
                planID: plan.id,
                succeeded: !plan.diagnostics.contains { $0.severity == .fatal },
                startedAt: startedAt,
                finishedAt: Date(),
                messages: messages,
                diagnostics: plan.diagnostics
            )
        }

        private func diagnose(
            _ project: XcodeGenerationOptimization.XcodeProject.Project
        ) async -> [XcodeGenerationOptimization.Diagnostic.Record] {
            var records: [XcodeGenerationOptimization.Diagnostic.Record] = []

            if project.rootPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                records.append(
                    .init(
                        id: "diagnostic.project.root.empty",
                        message: "Project root path is empty.",
                        severity: .fatal,
                        category: .projectStructure
                    )
                )
            }

            if project.schemes.isEmpty && project.kind != .swiftPackage {
                records.append(
                    .init(
                        id: "diagnostic.project.scheme.missing",
                        message: "No Xcode schemes were registered for this project.",
                        severity: .warning,
                        category: .projectStructure,
                        path: project.rootPath
                    )
                )
            }

            if project.targets.isEmpty {
                records.append(
                    .init(
                        id: "diagnostic.project.target.missing",
                        message: "No targets were registered for this project.",
                        severity: .warning,
                        category: .projectStructure,
                        path: project.rootPath
                    )
                )
            }

            return records
        }

        private func suggest(
            project: XcodeGenerationOptimization.XcodeProject.Project,
            diagnostics: [XcodeGenerationOptimization.Diagnostic.Record]
        ) async -> [XcodeGenerationOptimization.Suggestion.Record] {
            var records: [XcodeGenerationOptimization.Suggestion.Record] = [
                .init(
                    id: "suggestion.index.before.generate",
                    title: "Index before generation",
                    summary: "Scan and index project files before generating new files.",
                    expectedImpact: "Reduces duplicate output, ambiguous types, and incorrect imports.",
                    category: .indexing,
                    priority: .high,
                    confidence: .high,
                    affectedPaths: [project.rootPath],
                    suggestedOperations: [.scan, .index, .classify, .generate]
                ),
                .init(
                    id: "suggestion.validate.before.build",
                    title: "Validate before build",
                    summary: "Run validation before invoking Swift or Xcode builds.",
                    expectedImpact: "Catches missing imports, duplicate declarations, invalid package references, and broken targets earlier.",
                    category: .validation,
                    priority: .critical,
                    confidence: .high,
                    affectedPaths: [project.rootPath],
                    suggestedOperations: [.validate, .build]
                ),
                .init(
                    id: "suggestion.normalize.package.references",
                    title: "Normalize package references",
                    summary: "Centralize package dependency references before generating additional modules.",
                    expectedImpact: "Prevents invalid redeclarations, duplicate symbols, and accidental dependency drift.",
                    category: .package,
                    priority: .critical,
                    confidence: .high,
                    affectedPaths: project.packageDependencies.compactMap(\.url),
                    suggestedOperations: [.index, .optimize, .validate]
                )
            ]

            if project.settings.enableGeneratedTests {
                records.append(
                    .init(
                        id: "suggestion.generate.smoke.tests",
                        title: "Generate smoke tests",
                        summary: "Create compile-level tests for generated screens, models, and service shells.",
                        expectedImpact: "Makes generated output safer to refactor and easier to verify in CLI workflows.",
                        category: .test,
                        priority: .medium,
                        confidence: .medium,
                        affectedPaths: [project.rootPath],
                        suggestedOperations: [.generate, .test]
                    )
                )
            }

            if diagnostics.contains(where: { $0.severity == .warning || $0.severity == .error || $0.severity == .fatal }) {
                records.append(
                    .init(
                        id: "suggestion.resolve.diagnostics.first",
                        title: "Resolve diagnostics before production",
                        summary: "Project diagnostics should be resolved before packaging or publishing.",
                        expectedImpact: "Improves build reliability and prevents broken local or store distribution.",
                        category: .build,
                        priority: .high,
                        confidence: .high,
                        affectedPaths: [project.rootPath],
                        suggestedOperations: [.validate, .build, .report]
                    )
                )
            }

            return records
        }

        private func makeOperations(
            profile: XcodeGenerationOptimization.Generation.Profile
        ) -> [XcodeGenerationOptimization.Generation.Operation] {
            var operations: [XcodeGenerationOptimization.Generation.Operation] = [
                .scan,
                .index,
                .classify,
                .optimize,
                .suggest,
                .generate,
                .validate,
                .build
            ]

            if profile.includeTests {
                operations.append(.test)
            }

            operations.append(.package)

            if profile.distribution == .store {
                operations.append(.publish)
            }

            operations.append(.report)

            return operations
        }

        private func makeCommands(
            project: XcodeGenerationOptimization.XcodeProject.Project,
            profile: XcodeGenerationOptimization.Generation.Profile
        ) -> [XcodeGenerationOptimization.Command.Record] {
            switch project.kind {
            case .swiftPackage:
                return makeSwiftPackageCommands(project: project, profile: profile)

            case .xcodeproj, .workspace:
                return makeXcodeCommands(project: project, profile: profile)

            case .appBundle, .unknown:
                return []
            }
        }

        private func makeSwiftPackageCommands(
            project: XcodeGenerationOptimization.XcodeProject.Project,
            profile: XcodeGenerationOptimization.Generation.Profile
        ) -> [XcodeGenerationOptimization.Command.Record] {
            var commands: [XcodeGenerationOptimization.Command.Record] = [
                .init(
                    id: "command.swift.build",
                    executable: "/usr/bin/swift",
                    arguments: [
                        "build",
                        "--configuration",
                        project.settings.preferredConfiguration.rawValue
                    ],
                    workingDirectory: project.rootPath,
                    purpose: "Build Swift package."
                )
            ]

            if profile.includeTests {
                commands.append(
                    .init(
                        id: "command.swift.test",
                        executable: "/usr/bin/swift",
                        arguments: ["test"],
                        workingDirectory: project.rootPath,
                        purpose: "Run Swift package tests."
                    )
                )
            }

            return commands
        }

        private func makeXcodeCommands(
            project: XcodeGenerationOptimization.XcodeProject.Project,
            profile: XcodeGenerationOptimization.Generation.Profile
        ) -> [XcodeGenerationOptimization.Command.Record] {
            let schemeName = project.schemes.first?.name ?? project.name

            var baseArguments: [String] = []

            switch project.kind {
            case .workspace:
                baseArguments += [
                    "-workspace",
                    "\(project.name).xcworkspace"
                ]

            case .xcodeproj:
                baseArguments += [
                    "-project",
                    "\(project.name).xcodeproj"
                ]

            default:
                break
            }

            baseArguments += [
                "-scheme",
                schemeName,
                "-configuration",
                project.settings.preferredConfiguration.rawValue.capitalized
            ]

            var commands: [XcodeGenerationOptimization.Command.Record] = [
                .init(
                    id: "command.xcodebuild.build",
                    executable: "/usr/bin/xcodebuild",
                    arguments: baseArguments + ["build"],
                    workingDirectory: project.rootPath,
                    purpose: "Build Xcode project."
                )
            ]

            if profile.includeTests {
                commands.append(
                    .init(
                        id: "command.xcodebuild.test",
                        executable: "/usr/bin/xcodebuild",
                        arguments: baseArguments + ["test"],
                        workingDirectory: project.rootPath,
                        purpose: "Run Xcode tests."
                    )
                )
            }

            commands.append(
                .init(
                    id: "command.xcodebuild.archive",
                    executable: "/usr/bin/xcodebuild",
                    arguments: baseArguments + [
                        "archive",
                        "-archivePath",
                        "dist/\(project.name).xcarchive"
                    ],
                    workingDirectory: project.rootPath,
                    purpose: "Archive Xcode project for local, signed, or store distribution."
                )
            )

            return commands
        }

        private func makeArtifacts(
            project: XcodeGenerationOptimization.XcodeProject.Project,
            profile: XcodeGenerationOptimization.Generation.Profile
        ) -> [XcodeGenerationOptimization.Artifact.Record] {
            var records: [XcodeGenerationOptimization.Artifact.Record] = [
                .init(
                    id: "artifact.report.plan",
                    kind: .report,
                    path: "\(project.rootPath)/reports/generation-plan.json",
                    purpose: "Serialized generation optimization plan."
                ),
                .init(
                    id: "artifact.log.build",
                    kind: .log,
                    path: "\(project.rootPath)/logs/build.log",
                    purpose: "Captured build output."
                )
            ]

            if profile.distribution == .local || profile.distribution == .signed || profile.distribution == .store {
                records.append(
                    .init(
                        id: "artifact.app.bundle",
                        kind: .appBundle,
                        path: "\(project.rootPath)/dist/\(project.name).app",
                        purpose: "Generated macOS application bundle."
                    )
                )
            }

            if profile.distribution == .store {
                records.append(
                    .init(
                        id: "artifact.store.manifest",
                        kind: .manifest,
                        path: "\(project.rootPath)/dist/store-manifest.json",
                        purpose: "Store publishing metadata."
                    )
                )
            }

            return records
        }
    }
}


// MARK: - Convenience Factory

public extension XcodeGenerationOptimization {
    static func makeProject(
        id: String,
        name: String,
        rootPath: String,
        kind: XcodeProject.Kind = .xcodeproj,
        platform: XcodeProject.Platform = .macOS
    ) -> XcodeProject.Project {
        XcodeProject.Project(
            id: id,
            name: name,
            rootPath: rootPath,
            kind: kind,
            schemes: [
                .init(id: "scheme.\(name)", name: name, isShared: true)
            ],
            targets: [
                .init(
                    id: "target.\(name)",
                    name: name,
                    product: .app,
                    platform: platform
                )
            ],
            packageDependencies: [],
            settings: .init()
        )
    }
}
