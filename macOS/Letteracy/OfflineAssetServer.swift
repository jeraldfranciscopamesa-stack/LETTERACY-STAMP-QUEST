import Foundation
import Network

final class OfflineAssetServer {
    static let host = "127.0.0.1"
    private static let port: NWEndpoint.Port = 38_418

    private let queue = DispatchQueue(label: "com.letteracy.offline-assets")
    private var listener: NWListener?
    private var started = false
    private var startCallbacks: [(Result<URL, Error>) -> Void] = []

    func start(completion: @escaping (Result<URL, Error>) -> Void) {
        queue.async {
            if self.started {
                completion(.success(self.baseURL))
                return
            }
            self.startCallbacks.append(completion)
            guard self.listener == nil else { return }

            do {
                let parameters = NWParameters.tcp
                parameters.requiredLocalEndpoint = .hostPort(
                    host: .ipv4(.loopback),
                    port: Self.port
                )
                let listener = try NWListener(using: parameters)
                self.listener = listener
                listener.newConnectionHandler = { [weak self] connection in
                    self?.serve(connection)
                }
                listener.stateUpdateHandler = { [weak self] state in
                    guard let self else { return }
                    switch state {
                    case .ready:
                        self.started = true
                        self.finishStart(.success(self.baseURL))
                    case .failed(let error):
                        self.listener?.cancel()
                        self.listener = nil
                        self.finishStart(.failure(error))
                    default:
                        break
                    }
                }
                listener.start(queue: self.queue)
            } catch {
                self.finishStart(.failure(error))
            }
        }
    }

    private var baseURL: URL {
        URL(string: "http://\(Self.host):\(Self.port.rawValue)/index.html")!
    }

    private func finishStart(_ result: Result<URL, Error>) {
        let callbacks = startCallbacks
        startCallbacks.removeAll()
        callbacks.forEach { $0(result) }
    }

    private func serve(_ connection: NWConnection) {
        connection.start(queue: queue)
        receiveRequest(on: connection, buffer: Data())
    }

    private func receiveRequest(on connection: NWConnection, buffer: Data) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 16_384) {
            [weak self] data, _, isComplete, error in
            guard let self else {
                connection.cancel()
                return
            }
            var request = buffer
            if let data { request.append(data) }
            if request.range(of: Data([13, 10, 13, 10])) != nil {
                self.respond(to: connection, request: request)
            } else if isComplete || error != nil || request.count > 64 * 1024 {
                self.send(connection, status: 400, mime: "text/plain", body: Data("Bad Request".utf8))
            } else {
                self.receiveRequest(on: connection, buffer: request)
            }
        }
    }

    private func respond(to connection: NWConnection, request: Data) {
        guard let text = String(data: request, encoding: .utf8),
              let line = text.components(separatedBy: "\r\n").first else {
            send(connection, status: 400, mime: "text/plain", body: Data("Bad Request".utf8))
            return
        }
        let parts = line.split(separator: " ")
        guard parts.count >= 2, parts[0] == "GET" else {
            send(connection, status: 405, mime: "text/plain", body: Data("Method Not Allowed".utf8))
            return
        }

        let requestedPath = String(parts[1]).split(separator: "?", maxSplits: 1).first.map(String.init) ?? "/"
        let decodedPath = requestedPath.removingPercentEncoding ?? requestedPath
        let components = decodedPath.split(separator: "/", omittingEmptySubsequences: true)
        guard !components.contains(".."), !decodedPath.contains("\\"),
              let root = Bundle.main.resourceURL?.appendingPathComponent("www", isDirectory: true) else {
            send(connection, status: 403, mime: "text/plain", body: Data("Forbidden".utf8))
            return
        }

        let fileComponents = components.isEmpty ? ["index.html"] : components.map(String.init)
        let fileURL = fileComponents.reduce(root) {
            $0.appendingPathComponent($1, isDirectory: false)
        }.standardizedFileURL
        let rootPath = root.standardizedFileURL.path + "/"
        guard fileURL.path.hasPrefix(rootPath),
              let body = try? Data(contentsOf: fileURL) else {
            send(connection, status: 404, mime: "text/plain", body: Data("Not Found".utf8))
            return
        }
        send(connection, status: 200, mime: Self.mimeType(for: fileURL.pathExtension), body: body)
    }

    private func send(_ connection: NWConnection, status: Int, mime: String, body: Data) {
        let reason = status == 200 ? "OK" : status == 403 ? "Forbidden" :
            status == 404 ? "Not Found" : status == 405 ? "Method Not Allowed" : "Bad Request"
        var response = Data(
            "HTTP/1.1 \(status) \(reason)\r\nContent-Type: \(mime)\r\nContent-Length: \(body.count)\r\nConnection: close\r\nCache-Control: no-store\r\n\r\n".utf8
        )
        response.append(body)
        connection.send(content: response, completion: .contentProcessed { _ in
            connection.cancel()
        })
    }

    private static func mimeType(for extensionName: String) -> String {
        switch extensionName.lowercased() {
        case "html": return "text/html; charset=utf-8"
        case "css": return "text/css; charset=utf-8"
        case "js": return "application/javascript; charset=utf-8"
        case "json", "webmanifest": return "application/json; charset=utf-8"
        case "svg": return "image/svg+xml"
        case "png": return "image/png"
        case "jpg", "jpeg": return "image/jpeg"
        case "webp": return "image/webp"
        case "woff": return "font/woff"
        case "woff2": return "font/woff2"
        case "ttf": return "font/ttf"
        case "mp3": return "audio/mpeg"
        case "ogg": return "audio/ogg"
        case "wav": return "audio/wav"
        default: return "application/octet-stream"
        }
    }
}
