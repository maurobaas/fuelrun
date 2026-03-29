import SwiftUI

struct FuelProductCard: View {
    let product: FuelProduct

    var body: some View {
        VStack(spacing: FRSpacing.sm) {
            Text(product.emoji)
                .font(.system(size: 28))

            Text(product.name)
                .font(FRTypography.caption)
                .foregroundStyle(Color.frTextPrimary)
                .lineLimit(2)
                .multilineTextAlignment(.center)

            Text(product.carbsGrams.carbsWithUnit)
                .font(FRTypography.callout)
                .fontWeight(.bold)
                .foregroundStyle(Color.frPrimary)

            Text(product.servingDescription)
                .font(.system(size: 11))
                .foregroundStyle(Color.frTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(FRSpacing.sm)
        .background(Color.frSurface.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: FRRadius.sm))
    }
}

#Preview {
    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: FRSpacing.sm) {
        ForEach(FuelProductCatalog.products.prefix(4)) { product in
            FuelProductCard(product: product)
        }
    }
    .padding()
    .background(Color.frBackground)
}
