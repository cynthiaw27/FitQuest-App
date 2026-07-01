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

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack {
                HStack {
                    Text("ME")
                        .padding()
                        .background(.blue)
                    Text("FRIENDS")
                        .padding()
                        .background(.purple)
                }
                Spacer()
                Text("User7148903526")
                Image("player")
                    .frame(width: 40, height:  40)
                    .padding(50)
                Spacer()
            }
            Button {
                dismiss() // built in for sheets
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 50, weight: .bold))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, .gray)
            }
            Spacer()
                .frame(width: 20, height: 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct MenuView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack {
                HStack {
                    Text("SPOTIFY")
                    Spacer()
                    Text("ROUTE")
                    Spacer()
                }
                .padding(20)
                Spacer()
            }
            Button {
                dismiss() // built in for sheets
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 50, weight: .bold))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.green, .black)
            }
            Spacer()
                .frame(width: 20, height: 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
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
    @State private var showingProfile = false
    @State private var showingMenu = false
    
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
            
            HStack(alignment: .bottom) {
                VStack(alignment: .center) {
                    Button {
                        print("User's profile clicked")
                        showingProfile = true
                    } label: {
                        Image(systemName: "person.crop.circle.fill")
//                            .fill(Color(white: 0.85))
                            .foregroundColor(Color.black)
                            .font(.system(size: 80))
//                            .padding(.leading, 40)
                    }
                    Text("User7148903526")
                        .padding(.leading, 20)
                    Spacer()
                        .frame(width: 10, height: 30)

                }
                
                Spacer()
                VStack {
                    Image(systemName: "map.circle.fill")
                        .font(.system(size: 60))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.brown, .yellow)
                        .offset(y: 100)
                    Spacer()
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
                        Image(systemName: "location.fill")
                            .font(.system(size: 45))
                            .foregroundStyle(
                                Color(
                                    hue: 0.60,
                                    saturation: 1.0,
                                    brightness: 0.8
                                )
                            )
                    }
                    
                    Button {
                        print("Menu icon clicked")
                        showingMenu = true
                    } label: {
                        ZStack {
                            Rectangle()
                                .fill(Color(white: 0.85))
                                .frame(width: 120, height: 40)
                                .padding(.vertical, 20)
                            HStack {
                                Image(systemName: "headphones.circle.fill")
                                    .font(.system(size: 30))
                                    .foregroundStyle(.white, .green)
                                Text("music")
                            }
                        }
                    }
                }
                .padding(.vertical, 20)
            }
            .mapStyle(
                .standard(
                    elevation: .flat
                )
            )
            .ignoresSafeArea() // lets map fill up entire screen
            .sheet(isPresented: $showingProfile) {
                ProfileView()
                    .background(Color.teal)
            }
            .sheet(isPresented: $showingMenu) {
                MenuView()
                    .background(Color.teal)
            }
            
        }
    }
}

#Preview {
    ContentView()
}
