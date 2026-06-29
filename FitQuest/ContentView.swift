//
//  ContentView.swift
//  FitQuest
//
//  Created by Cynthia Wang on 6/27/26.
//

import SwiftUI
import MapKit
import CoreLocation

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var currentLocation: CLLocation?
    private var lastLocation: CLLocation?

    override init() {
        super.init()
        manager.delegate = self
        manager.requestWhenInUseAuthorization()
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) { // start getting GPS updates
        if manager.authorizationStatus == .authorizedWhenInUse {
            manager.startUpdatingLocation()
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
            if let lastLocation {
                let distanceMoved = location.distance(from: lastLocation)
                if distanceMoved < 5 { // only update loc/coordinates if there's movement past 5 meters
                    return
                }
            }
        lastLocation = location
        currentLocation = location
        
        print("Latitude:", location.coordinate.latitude)
        print("Longitude:", location.coordinate.longitude)
        
    }
}

struct ContentView: View {
    @StateObject private var locationManager = LocationManager()
    @State private var cameraPosition: MapCameraPosition = .userLocation(
            fallback: .automatic
        )
//    @State private var cameraPitch: CGFloat = 65
    private let cameraBounds = MapCameraBounds(
        minimumDistance: 90,
        maximumDistance: 300
    )
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Map(position: $cameraPosition, bounds: cameraBounds, interactionModes: [.pan, .zoom, .rotate]) {
                if let location = locationManager.currentLocation { // if currentLocation contains a value (at init it is nil)
                    Annotation("", coordinate: location.coordinate) {
                        Image("player")
                            .resizable()
                            .frame(width: 150, height: 90)
                    }
                }
                
            }
            
            .onChange(of: locationManager.currentLocation) { _, location in
                guard let location else { return }
                
                withAnimation(.linear(duration: 0.5)) {
                    cameraPosition = .camera(
                        MapCamera(
                            centerCoordinate: location.coordinate,
                            distance: 90,
                            heading: location.course,
                            pitch: 65
                        )
                    )
                }
            }
            
            HStack {
                Button {
                    print("User's profile clicked")
                } label: {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 80, height: 80)
                        .padding(.leading, 30)
                }
                Spacer()
                VStack {
                    Button {
                        print("Curr loc icon clicked")
                        if let location = locationManager.currentLocation {
                            withAnimation(.linear(duration: 0.5)) {
                                cameraPosition = .camera(
                                    MapCamera(
                                        centerCoordinate: location.coordinate,
                                        distance: 90,
                                        heading: location.course,
                                        pitch: 65
                                    )
                                )
                            }
                        }
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 35))
                    }
                    
                    Button {
                        print("Menu icon clicked")
                    } label: {
                        Rectangle()
                            .fill(Color.purple)
                            .frame(width: 100, height: 40)
                            .padding(.trailing, 30)
                    }
                }
                .padding(.bottom, 30)
                
            }
            .ignoresSafeArea() // lets map fill up entire screen
        }
    }
}

#Preview {
    ContentView()
}
