import SwiftUI
import AVKit
import AVFoundation

struct ContentView: View {
    @AppStorage("streamURL") private var streamURLString = "http://192.168.1"
    @State private var player: AVPlayer?
    @State private var statusMessage = "Enter your PC stream URL and tap Connect"
    @State private var isPlaying = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                ZStack {
                    Color.black
                    if let player {
                        VideoPlayer(player: player)
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: "tv.and.mediabox")
                                .font(.system(size: 44))
                                .foregroundStyle(.gray)
                            Text("No Active Stream")
                                .foregroundStyle(.gray)
                        }
                    }
                }
                .frame(height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 6) {
                    Text("PC Stream URL")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("http://192.168.1", text: $streamURLString)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }

                HStack(spacing: 12) {
                    Button(action: startStream) {
                        Label("Connect", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)

                    Button(role: .destructive, action: stopStream) {
                        Label("Stop", systemImage: "stop.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .disabled(!isPlaying)
                }

                Text(statusMessage)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Spacer()
            }
            .padding()
            .navigationTitle("PC Stream")
        }
    }

    private func startStream() {
        let trimmed = streamURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed), url.scheme != nil else {
            statusMessage = "Invalid URL. Example: http://192.168.1"
            return
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            statusMessage = "Audio session warning: \(error.localizedDescription)"
        }

        let newPlayer = AVPlayer(url: url)
        player = newPlayer
        newPlayer.play()
        isPlaying = true
        statusMessage = "Streaming from \(trimmed)"
    }

    private func stopStream() {
        player?.pause()
        player = nil
        isPlaying = false
        statusMessage = "Stream stopped"
    }
}
