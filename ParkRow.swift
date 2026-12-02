import SwiftUI

struct ParkRow: View {
    let park: Park
    var body: some View {
        Rectangle()
            .aspectRatio(4/3, contentMode: .fit)
            .overlay {
                AsyncImage(url: park.images.first.flatMap { URL(string: $0.url) }) { image in
                    image.resizable().scaledToFill()
                } placeholder: { Color(.systemGray4) }
            }
            .overlay(alignment: .bottomLeading) {
                LinearGradient(colors: [.clear, .black.opacity(0.8)], startPoint: .center, endPoint: .bottom)
                Text(park.name).font(.title).bold().foregroundStyle(.white).padding()
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal)
    }
}
