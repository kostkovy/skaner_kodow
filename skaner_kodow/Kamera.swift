//
//  Kamera.swift
//  skaner_kodow
//
//  Created by Kostkovy on 12/12/2026.
//

import SwiftUI
import UIKit

struct Kamera: View {
    @Environment(\.dismiss) private var zamknij
    @State private var produkty = [
        Produkt(nazwa: "Tymbark", kalorycznosc: "300"),
        Produkt(nazwa: "Ryz", kalorycznosc: "200")
    ]
    @State private var zdjecie = UIImage()

    var body: some View {
        ImagePicker(sourceType: .camera, selectedImage: $zdjecie)
            .ignoresSafeArea()
            .onReceive(NotificationCenter.default.publisher(for: .deviceDidShakeNotification)) { _ in
                zamknij()
            }
    }
}
