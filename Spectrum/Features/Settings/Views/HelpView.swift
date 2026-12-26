
import SwiftUI

struct HelpView: View {

    var body: some View {
        ZStack {
            Color(hex: "0A1220")
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "questionmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(Color(hex: "60A5FA"))

                Text("Help & Feedback")
                    .font(.title.bold())
                    .foregroundStyle(.white)

                Text("Need help using Spectrum? Support and feedback options will be available here.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.65))
            }
            .padding(28)
        }
        .navigationTitle("Help")
        .preferredColorScheme(.dark)
    }
}

#Preview {
    NavigationStack {
        HelpView()
    }
}
