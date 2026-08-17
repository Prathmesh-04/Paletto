import SwiftUI

struct PaletteCard: View {
    
    let item: PaletteItem
    
    var body: some View {
        HStack(spacing: 16) {
            
            // Image
            Image(uiImage: item.image)
                .resizable()
                .scaledToFill()
                .frame(width: 130, height: 100)
                .clipShape(
                    RoundedRectangle(cornerRadius: 14)
                )
            
            // Date + colors
            VStack(alignment: .leading, spacing: 14) {
                
                Text(item.createdAt, style: .date)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.paletteGreen)
                
                HStack(spacing: 8) {
                    ForEach(
                        item.colors.indices,
                        id: \.self
                    ) { index in
                        
                        Circle()
                            .fill(
                                Color(uiColor: item.colors[index])
                            )
                            .frame(width: 25, height: 25)
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundStyle(.orange)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.35))
        )
    }
}
