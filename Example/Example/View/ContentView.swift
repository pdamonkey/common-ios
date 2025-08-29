//
//  ContentView.swift
//  Example
//
//  Created by Matthew Gallagher on 07/08/2025.
//

import Common
import OSLog
import SwiftUI

struct ContentView: View {
    @State private var logEntries: [OSLogEntryLog]?
    @State private var networkResponse: PostmanResponse?
    @State private var networkError: Network.Error?
    @State private var keychainResponse: KeychainResponse?
    @State private var isLoading = false

    let logFont = Font
        .system(size: 12)
        .monospaced()

    var body: some View {
        ZStack {
            NavigationStack {
                Form {
                    networkSection
                    keychainSection
                    loggingSection
                    versionSection
                }
                .listSectionSpacing(.compact)
                .toolbar {
                    Button(action: { showLogs() }) {
                        Label("Show Logs", systemImage: "list.clipboard")
                    }
                }
                .navigationTitle("Common Example")
            }

            if isLoading {
                ProgressView()
                    .controlSize(.extraLarge)
            }
        }
        .sheet(item: $networkResponse) { response in
            networkResultSheet(response: response)
        }
        .sheet(item: $networkError) { error in
            networkErrorSheet(error: error)
        }
        .sheet(item: $logEntries) { logEntries in
            logsSheet(logEntries: logEntries)
        }
        .sheet(item: $keychainResponse) { response in
            keychainSheet(response: response)
        }
    }

    // MARK: - Views
    private var networkSection: some View {
        Section {
            Button(action: {
                Task {
                    try await sendNetworkRequest()
                }
            }) {
                Text("Test Network Request")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Button(action: {
                Task {
                    await sendFailingNetworkRequest()
                }
            }) {
                Text("Test Failing Network Request")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .controlSize(.large)

            Button(action: {
                Task {
                    await sendErrorStatusNetworkRequest()
                }
            }) {
                Text("Test Error Status Network Request")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .controlSize(.large)
        } header: {
            Label("Network", systemImage: "network")
        }
        .listRowSeparator(.hidden)
    }

    private var loggingSection: some View {
        Section {
            Button(action: {
                debug("debug message", context: .example)
                info("info message", context: .example)
                notice("notice message", context: .example)
                raiseError(ExampleError.testError, message: "additional error message", context: .example)
                fault(ExampleError.testFault, context: .example)
            }) {
                Text("Test Logging")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Button(action: {
                navigation(screen: .init(name: "example_screen"), context: .example)
            }) {
                Text("Test Analytics (Navigation)")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Button(action: {
                action(screen: .init(name: "example_screen"), item: .init(name: "action_button"), action: .tap, data: .init(key: "value", value: 10), context: .example)
            }) {
                Text("Test Analytics (Action)")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Button(action: {
                event(screen: .init(name: "example_screen"), event: .init(name: "event"), context: .example)
            }) {
                Text("Test Analytics (Event)")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        } header: {
            Label("Logging", systemImage: "list.clipboard")
        }
        .listRowSeparator(.hidden)
    }

    private var keychainSection: some View {
        Section {
            Button(action: storeInKeychain) {
                Text("Save to Keychain")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Button(action: retrieveFromKeychain) {
                Text("Retrieve from Keychain")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Button(action: deleteFromKeychain) {
                Text("Delete from Keychain")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(.red)
        } header: {
            Label("Keychain", systemImage: "lock.square.stack")
        }
        .listRowSeparator(.hidden)
    }

    private func storeInKeychain() {
        Task {
            do {
                let value = "test-value"
                try await Keychain.store(value: value, key: Constant.keychainKey)
                keychainResponse = .init(response: "Stored for key [\(Constant.keychainKey)]. Value: \(value)", error: nil)
            } catch {
                keychainResponse = .init(response: "Could not store the value", error: error as? Keychain.Error)
            }
        }
    }

    private func retrieveFromKeychain() {
        Task {
            do {
                let value = try await Keychain.retrieveString(key: Constant.keychainKey)
                keychainResponse = .init(response: "Stored value for key [\(Constant.keychainKey)] is \(value)", error: nil)
            } catch {
                keychainResponse = .init(response: "Could not retrieve the value", error: error as? Keychain.Error)
            }
        }
    }

    private func deleteFromKeychain() {
        Task {
            do {
                try await Keychain.delete(key: Constant.keychainKey)
                keychainResponse = .init(response: "Value deleted for key [\(Constant.keychainKey)]", error: nil)
            } catch {
                keychainResponse = .init(response: "Could not delete the value", error: error as? Keychain.Error)
            }
        }
    }

    private var versionSection: some View {
        Section {} footer: {
            Text("Version \(Bundle.main.version)")
        }
    }

    // MARK: - Sheets
    private func networkResultSheet(response: PostmanResponse) -> some View {
        Form {
            Section {} header: {
                Text("Network Response")
                    .font(.headline)
            }
            .padding(.top)

            Section {
                LabeledContent("App", value: response.args.app)
                LabeledContent("SDK", value: response.args.sdk)
            } header: {
                Text("Contents")
            }

            Section {
                LabeledContent("Accept Encoding", value: response.headers["accept-encoding"] ?? "empty")
                LabeledContent("Host", value: response.headers["host"] ?? "empty")
                LabeledContent("User Agent", value: response.headers["user-agent"] ?? "empty")
            } header: {
                Text("Headers")
            }
        }
    }

    private func networkErrorSheet(error: Network.Error) -> some View {
        ScrollView {
            Text("Network Error")
                .font(.headline)
                .padding(.top)

            Text(error.localizedDescription)
                .font(logFont)
                .padding()
        }
    }

    private func logsSheet(logEntries: [OSLogEntryLog]) -> some View {
        ScrollView {
            Text("Logs")
                .font(.headline)
                .padding(.top)

            VStack(alignment: .leading) {
                ForEach(logEntries) { entry in
                    Text(entry.composedMessage)
                        .font(logFont)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }

    private func keychainSheet(response: KeychainResponse) -> some View {
        VStack(spacing: 20) {
            Text("Keychain Result")
                .font(.headline)
                .padding(.top)

            Text(response.response)

            if let error = response.error {
                Text(error.localizedDescription)
                    .font(.caption)
            }

            Spacer()
        }
        .presentationDetents([.medium])
    }

    // MARK: - Methods
    private func sendNetworkRequest() async throws {
        isLoading = true
        networkResponse = try await Network.get(url: URL(string: "https://postman-echo.com/get?sdk=common&app=sample")!)
        isLoading = false
    }

    private func sendFailingNetworkRequest() async {
        isLoading = true

        do {
            networkResponse = try await Network.get(url: URL(string: "https://does-not-exist.com")!)
        } catch {
            networkError = error as? Network.Error
            raiseError(error, context: .example)
        }

        isLoading = false
    }

    private func sendErrorStatusNetworkRequest() async {
        isLoading = true

        do {
            networkResponse = try await Network.get(url: URL(string: "https://postman-echo.com/status/500")!)
        } catch {
            networkError = error as? Network.Error
            raiseError(error, context: .example)
        }

        isLoading = false
    }

    private func showLogs() {
        isLoading = true

        Task {
            guard let store = try? OSLogStore(scope: .currentProcessIdentifier) else {
                debug("Could not retrieve logs", context: .example); return
            }

            debug("Showing logs", context: .example)
            let logEntries = try? store.getEntries(at: nil, matching: NSPredicate(format: #"subsystem == "\#(LoggerContext.subsystem)""#)).compactMap{ $0 as? OSLogEntryLog }

            isLoading = false
            self.logEntries = logEntries
        }
    }

    // MARK: - KeychainResponse
    struct KeychainResponse: Identifiable {
        let id = UUID()
        let response: String
        let error: Keychain.Error?
    }

    // MARK: - Constant
    private enum Constant {
        static let keychainKey = "example"
    }
}

// MARK: - ExampleError
enum ExampleError: LocalizedError {
    case testError
    case testFault

    var errorDescription: String? {
        switch self {
        case .testError: "Test Error"
        case .testFault: "Test Fault"
        }
    }
}

// MARK: - OSLogEntryLog Identifiable
extension OSLogEntryLog: @retroactive Identifiable {
    public var id: UUID {
        UUID()
    }
}

extension [OSLogEntryLog]: @retroactive Identifiable {
    public var id: String {
        map { $0.id.uuidString }.joined(separator: "-")
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
