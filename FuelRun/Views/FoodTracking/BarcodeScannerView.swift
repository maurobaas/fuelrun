import SwiftUI
import AVFoundation

struct BarcodeScannerView: View {
    @Environment(\.dismiss) private var dismiss
    let onBarcodeScanned: (String) -> Void

    @State private var isFlashOn = false
    @State private var scannedCode: String?

    var body: some View {
        NavigationStack {
            ZStack {
                // Camera view
                BarcodeCameraView(
                    onBarcodeDetected: { code in
                        guard scannedCode == nil else { return }
                        scannedCode = code
                        let generator = UIImpactFeedbackGenerator(style: .medium)
                        generator.impactOccurred()
                        onBarcodeScanned(code)
                        dismiss()
                    }
                )
                .ignoresSafeArea()

                // Overlay with scanning guide
                VStack {
                    Spacer()

                    // Scanning frame
                    RoundedRectangle(cornerRadius: FRRadius.md)
                        .strokeBorder(Color.frPrimary, lineWidth: 3)
                        .frame(width: 280, height: 160)
                        .overlay {
                            // Corner accents
                            GeometryReader { geo in
                                let w = geo.size.width
                                let h = geo.size.height
                                let len: CGFloat = 30

                                Path { path in
                                    // Top-left
                                    path.move(to: CGPoint(x: 0, y: len))
                                    path.addLine(to: CGPoint(x: 0, y: 0))
                                    path.addLine(to: CGPoint(x: len, y: 0))
                                    // Top-right
                                    path.move(to: CGPoint(x: w - len, y: 0))
                                    path.addLine(to: CGPoint(x: w, y: 0))
                                    path.addLine(to: CGPoint(x: w, y: len))
                                    // Bottom-right
                                    path.move(to: CGPoint(x: w, y: h - len))
                                    path.addLine(to: CGPoint(x: w, y: h))
                                    path.addLine(to: CGPoint(x: w - len, y: h))
                                    // Bottom-left
                                    path.move(to: CGPoint(x: len, y: h))
                                    path.addLine(to: CGPoint(x: 0, y: h))
                                    path.addLine(to: CGPoint(x: 0, y: h - len))
                                }
                                .stroke(Color.frPrimary, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                            }
                            .padding(FRSpacing.xs)
                        }

                    Spacer()
                        .frame(height: FRSpacing.xl)

                    // Instructions
                    VStack(spacing: FRSpacing.sm) {
                        Text("Point camera at barcode")
                            .font(FRTypography.headline)
                            .foregroundStyle(.white)
                        Text("Align the barcode within the frame")
                            .font(FRTypography.body)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    .padding(FRSpacing.md)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: FRRadius.md))

                    Spacer()
                        .frame(height: FRSpacing.xxl)
                }
            }
            .navigationTitle("Scan Barcode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isFlashOn.toggle()
                    } label: {
                        Image(systemName: isFlashOn ? "flashlight.on.fill" : "flashlight.off.fill")
                            .foregroundStyle(.white)
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - AVFoundation Camera Wrapper

struct BarcodeCameraView: UIViewControllerRepresentable {
    let onBarcodeDetected: (String) -> Void

    func makeUIViewController(context: Context) -> BarcodeScannerController {
        let controller = BarcodeScannerController()
        controller.onBarcodeDetected = onBarcodeDetected
        return controller
    }

    func updateUIViewController(_ uiViewController: BarcodeScannerController, context: Context) {}
}

class BarcodeScannerController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    var onBarcodeDetected: ((String) -> Void)?
    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var hasDetected = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCamera()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let session = captureSession, !session.isRunning {
            DispatchQueue.global(qos: .userInitiated).async {
                session.startRunning()
            }
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let session = captureSession, session.isRunning {
            DispatchQueue.global(qos: .userInitiated).async {
                session.stopRunning()
            }
        }
    }

    private func setupCamera() {
        let session = AVCaptureSession()
        captureSession = session

        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device) else {
            showNoCameraView()
            return
        }

        if session.canAddInput(input) {
            session.addInput(input)
        }

        let output = AVCaptureMetadataOutput()
        if session.canAddOutput(output) {
            session.addOutput(output)
            output.setMetadataObjectsDelegate(self, queue: .main)
            output.metadataObjectTypes = [
                .ean8, .ean13, .upce, .code128, .code39, .code93, .itf14
            ]
        }

        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.frame = view.bounds
        layer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(layer)
        previewLayer = layer

        DispatchQueue.global(qos: .userInitiated).async {
            session.startRunning()
        }
    }

    private func showNoCameraView() {
        let label = UILabel()
        label.text = "Camera not available"
        label.textColor = .white
        label.textAlignment = .center
        label.frame = view.bounds
        label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(label)
        view.backgroundColor = .black
    }

    func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard !hasDetected,
              let object = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              let code = object.stringValue else { return }

        hasDetected = true
        onBarcodeDetected?(code)
    }
}
