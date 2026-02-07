//
//  HomeView.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 07.02.2026.
//

import SwiftUI
import CoreLocation

struct HomeView: View {

    @EnvironmentObject private var location: LocationStore
    @StateObject private var vm = HomeViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {

                Text(LocalizedStringKey("home.placeholder"))

                // Location status
                Text("Location status: \(statusText(location.authorizationStatus))")
                    .font(.footnote)
                    .opacity(0.8)

                if let loc = location.currentLocation {
                    VStack(spacing: 6) {
                        Text("Lat: \(loc.coordinate.latitude)")
                        Text("Lon: \(loc.coordinate.longitude)")
                    }
                    .font(.callout)
                } else {
                    Text("No location yet")
                        .font(.callout)
                        .opacity(0.8)
                }

                Divider().padding(.vertical, 4)

                // Fetch button
                Button {
                    vm.refresh(using: location.currentLocation)
                } label: {
                    Text(vm.isLoading ? "Loading..." : "Fetch forecast")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(.thinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .disabled(vm.isLoading || location.currentLocation == nil)

                // ✅ Always-visible debug state (so we never get "nothing")
                VStack(spacing: 8) {
                    Text("Loading: \(vm.isLoading ? "true" : "false")")
                        .font(.footnote)
                        .opacity(0.8)

                    Text("AQI: \(vm.currentAQI.map(String.init) ?? "nil")")
                        .font(.callout)

                    Text("PM2.5: \(pmText(vm.currentPM25))")
                        .font(.callout)

                    Text("Forecast hours: \(vm.forecast.count)")
                        .font(.footnote)
                        .opacity(0.8)

                    if let err = vm.errorText {
                        Text(err)
                            .font(.footnote)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.top, 4)
                    } else {
                        Text("Error: nil")
                            .font(.footnote)
                            .opacity(0.6)
                    }
                }
                .padding(.top, 6)

                Spacer(minLength: 8)
            }
            .padding()
            .navigationTitle(Text(LocalizedStringKey("tab.home")))
        }
    }

    private func pmText(_ value: Double?) -> String {
        guard let value else { return "nil" }
        // компактно, чтобы не было 8.000000123
        return String(format: "%.2f", value)
    }

    private func statusText(_ status: CLAuthorizationStatus) -> String {
        switch status {
        case .notDetermined:
            return "notDetermined"
        case .restricted:
            return "restricted"
        case .denied:
            return "denied"
        case .authorizedAlways:
            return "authorizedAlways"
        case .authorizedWhenInUse:
            return "authorizedWhenInUse"
        @unknown default:
            return "unknown"
        }
    }
}
