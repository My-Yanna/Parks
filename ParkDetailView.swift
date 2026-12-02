import SwiftUI
import MapKit

struct ParkDetailView: View {
    let park: Park
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(park.fullName).font(.largeTitle).bold()
                Text(park.description)
            }.padding()
            ScrollView(.horizontal) {
                HStack(spacing: 16) {
                    ForEach(park.images) { image in
                        Rectangle()
                            .aspectRatio(7/5, contentMode: .fit)
                            .containerRelativeFrame(.horizontal, count: 9, span: 8, spacing: 16)
                            .overlay {
                                AsyncImage(url: URL(string: image.url)) { photo in
                                    photo.resizable().scaledToFill()
                                } placeholder: { Color(.systemGray4) }
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .accessibilityLabel(image.title)
                    }
                }.scrollTargetLayout()
            }
            .safeAreaPadding(.horizontal)
            .scrollTargetBehavior(.viewAligned)
            .scrollIndicators(.hidden)
            if let latitude = Double(park.latitude), let longitude = Double(park.longitude) {
                let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
                Map(initialPosition: .region(.init(center: coordinate, latitudinalMeters: 1_000_000, longitudinalMeters: 1_000_000))) {
                    Marker(park.name, coordinate: coordinate).tint(.purple)
                }
                .aspectRatio(1, contentMode: .fit)
                .cornerRadius(12)
                .padding()
            }
        }.navigationBarTitleDisplayMode(.inline)
    }
}
