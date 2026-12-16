//  MKImageTitleButtonExample.swift
//  Created by Fushanshui

import SwiftUI
import UIKit
import MKImageTitleButton

@main
struct MKImageTitleButtonExample: App {
    var body: some Scene {
        WindowGroup { MKDemoView() }
    }
}

struct MKDemoView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("MKImageTitleButton").font(.headline)
            MKControl().fixedSize()
        }
    }
}

struct MKControl: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let button = MKImageTitleButton.make(
            title: "收藏", titleColor: .systemBlue,
            image: UIImage(systemName: "star"),
            imagePlacement: .top, imagePadding: 8
        )
        button.addAction(UIAction { [weak button] _ in
            guard let button else { return }
            button.isSelected.toggle()
            button.setImage(UIImage(systemName: button.isSelected ? "star.fill" : "star"), for: .normal)
        }, for: .touchUpInside)
        return button
    }
    func updateUIView(_ uiView: UIView, context: Context) {}
}
