import SwiftUI

struct AnimatedTextFieldComponent: View {
    let title: String
    @Binding var text: String
    let icon: String
    var isMultiline: Bool = false
    var focused: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon).font(.caption)
                Text(title).font(.caption)
            }
            Group {
                if isMultiline {
                    TextField(title, text: $text, axis: .vertical).lineLimit(3...6)
                } else {
                    TextField(title, text: $text)
                }
            }
            .textFieldStyle(.roundedBorder)
        }
    }
}
