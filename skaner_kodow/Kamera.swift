//
//  Kamera.swift
//  Projekt
//
//  Created by barte on 26.11.2026.
//

import SwiftUI
import AVFoundation
import Vision

extension NSNotification.Name{
    public static let deviceDidShakeNotification = NSNotification.Name("DeviceShakeNotification")
}

extension UIWindow {
    open override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        super.motionEnded(motion, with: event)
        NotificationCenter.default.post(name: .deviceDidShakeNotification, object: event)
    }
}

struct Kamera: View {
    @State private var scannedString: String = "Scan a QR code or barcode"
    @Environment(\.dismiss) private var zamknij
    
    var body: some View {
        ZStack(alignment: .bottom) {
            
        }
        VStack {

        }

        .padding()
          .onReceive(NotificationCenter.default.publisher(for: .deviceDidShakeNotification))
            { _ in
                zamknij()

            }
    }
}

