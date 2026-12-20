import Foundation
import SwiftUI
import UIKit

// MARK: - 彩带庆祝

struct ConfettiView: UIViewRepresentable {
    func makeUIView(context: Context) -> ConfettiUIView {
        let view = ConfettiUIView()
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ uiView: ConfettiUIView, context: Context) { }
}

final class ConfettiUIView: UIView {
    private var emitter: CAEmitterLayer?
    private var started = false

    override func layoutSubviews() {
        super.layoutSubviews()
        emitter?.frame = bounds
        emitter?.emitterPosition = CGPoint(x: bounds.midX, y: -24)
        emitter?.emitterSize = CGSize(width: max(bounds.width, 320), height: 1)

        if !started, bounds.width > 0, window != nil {
            started = true
            start()
        }
    }

    private func start() {
        let emitterLayer = CAEmitterLayer()
        emitterLayer.frame = bounds
        emitterLayer.emitterShape = .line
        emitterLayer.emitterMode = .outline
        emitterLayer.emitterPosition = CGPoint(x: bounds.midX, y: -24)
        emitterLayer.emitterSize = CGSize(width: max(bounds.width, 320), height: 1)
        emitterLayer.renderMode = .unordered
        emitterLayer.beginTime = CACurrentMediaTime()

        let colors: [UIColor] = [
            UIColor(red: 1.00, green: 0.48, blue: 0.24, alpha: 1),
            UIColor(red: 1.00, green: 0.70, blue: 0.25, alpha: 1),
            UIColor(red: 0.31, green: 0.76, blue: 0.53, alpha: 1),
            UIColor(red: 0.42, green: 0.62, blue: 0.96, alpha: 1),
            UIColor(red: 0.91, green: 0.45, blue: 0.72, alpha: 1),
            UIColor(red: 0.60, green: 0.48, blue: 0.95, alpha: 1)
        ]

        var cells: [CAEmitterCell] = []
        for (index, color) in colors.enumerated() {
            guard let image = Self.particleImage(color: color, rounded: index % 2 == 0).cgImage else {
                continue
            }
            let cell = CAEmitterCell()
            cell.contents = image
            cell.birthRate = 8
            cell.lifetime = 5.0
            cell.lifetimeRange = 1.2
            cell.velocity = 360
            cell.velocityRange = 150
            cell.emissionLongitude = .pi / 2
            cell.emissionRange = .pi / 8
            cell.yAcceleration = 230
            cell.xAcceleration = 0
            cell.spin = 2.8
            cell.spinRange = 3.5
            cell.scale = 0.85
            cell.scaleRange = 0.35
            cell.scaleSpeed = -0.08
            cell.alphaSpeed = -0.10
            cells.append(cell)
        }

        emitterLayer.emitterCells = cells
        layer.addSublayer(emitterLayer)
        emitter = emitterLayer

        // 只喷射一小会儿，之后让彩带自然下落
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { [weak emitterLayer] in
            emitterLayer?.birthRate = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 6.5) { [weak self] in
            self?.emitter?.removeFromSuperlayer()
            self?.emitter = nil
        }
    }

    private static func particleImage(color: UIColor, rounded: Bool) -> UIImage {
        let size = CGSize(width: 20, height: 20)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            let cg = context.cgContext
            cg.setFillColor(color.cgColor)
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: 2, dy: 2)
            if rounded {
                cg.fillEllipse(in: rect)
            } else {
                cg.addPath(UIBezierPath(roundedRect: rect, cornerRadius: 5).cgPath)
                cg.fillPath()
            }
        }
    }
}
