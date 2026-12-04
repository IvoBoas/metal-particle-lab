import SwiftUI
import Playgrounds

struct ContentView: View {
	var body: some View {
		MetalView()
			.ignoresSafeArea()
			.frame(minWidth: 800, minHeight: 600)
	}
}

#if DEBUG
#Preview {
	ContentView()
}
#endif
