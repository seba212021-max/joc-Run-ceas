import SwiftUI

@main
struct ProbaApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 12) {
                Text("Proba instalării").font(.title.bold())
                Text("Aplicația de iPhone merge. Deschide „Proba” pe ceas: trebuie să vezi un cub care se rotește și numărul de cadre pe secundă.")
                    .multilineTextAlignment(.center)
            }
            .padding()
        }
    }
}
