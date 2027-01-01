import SwiftUI

@MainActor @Observable
final class ParentalGate {
    fileprivate struct Request: Identifiable {
        let id = UUID()
        let action: () -> Void
    }

    fileprivate var pending: Request?
    private var approved: Request?

    func request(requiresCheck: Bool, action: @escaping () -> Void) {
        guard pending == nil, approved == nil else { return }
        if requiresCheck {
            pending = Request(action: action)
        } else {
            action()
        }
    }

    fileprivate func finish(_ request: Request, success: Bool) {
        guard pending?.id == request.id else { return }
        if success { approved = request }
        pending = nil
    }

    // Wait for dismissal before presenting the requested sheet.
    fileprivate func didDismiss() {
        let request = approved
        approved = nil
        request?.action()
    }
}

extension View {
    @MainActor
    func parentalGate(_ gate: ParentalGate) -> some View {
        @Bindable var gate = gate
        return sheet(item: $gate.pending, onDismiss: gate.didDismiss) { request in
            CaregiverCheck(
                onSuccess: { gate.finish(request, success: true) },
                onCancel: { gate.finish(request, success: false) }
            )
            .presentationBackground(Color(uiColor: .systemBackground))
        }
    }
}

struct CaregiverCheck: View {
    let onSuccess: () -> Void
    let onCancel: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("gateMethod") private var method = GateMethod.math

    var body: some View {
        check.tint(colorScheme == .dark ? .mint : .accentColor)
    }

    @ViewBuilder
    private var check: some View {
        switch method {
        case .math:
            MathQuestionCheck(onSuccess: onSuccess, onCancel: onCancel)
        case .pin:
            PINCheck(onSuccess: onSuccess, onCancel: onCancel)
        case .deviceUnlock:
            DeviceUnlockCheck(onSuccess: onSuccess, onCancel: onCancel)
        }
    }
}
