import SwiftUI

struct CardView<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(FRSpacing.md)
            .background(Color.frCardBg)
            .clipShape(RoundedRectangle(cornerRadius: FRRadius.md))
            .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
    }
}

#Preview {
    CardView {
        VStack(alignment: .leading, spacing: FRSpacing.sm) {
            Text("Daily Carbs")
                .font(FRTypography.headline)
                .foregroundStyle(Color.frTextPrimary)
            Text("142g of 200g")
                .font(FRTypography.body)
                .foregroundStyle(Color.frTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding()
    .background(Color.frBackground)
}
