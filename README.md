# Lähi for iOS

A SwiftUI pharmacy finder for the Helsinki region. Use Core Location or choose a railway station to see nearby pharmacies ordered by distance. Each listing includes its address and walking directions in Apple Maps.

<img src="docs/finder.png" alt="Pharmacies near Helsinki Central Station in the iOS app" width="300">

## Run locally

Open `Lahi.xcodeproj` in Xcode, select the **Lahi** scheme and run on an iPhone or iPad simulator running iOS 17 or later. The standalone Xcode project includes the directory and has no external package dependencies.

## Try it

Select **Choose a station** and switch to Espoo Centre Station. To verify device positioning, set a custom simulator location to latitude 60.1712 and longitude 24.941828, then tap **Use my location** and grant access. Steissin Apteekki appears first at 0 m.

## Directory and coverage

The bundled directory contains 149 pharmacy listings from the City of Helsinki Service Map, retrieved on 2 December 2026. It covers Helsinki and surrounding municipalities. The app searches within 25 km of the selected point and returns up to five results. A listing shows proximity only. Opening hours and stock can change.

The source is service 57 in the [Helsinki Service Map API](https://api.hel.fi/servicemap/v2/unit/?service=57). The extract keeps the Finnish names, addresses, municipalities and coordinates. It omits two HUS units that dispense medicines for specific treatments. The snapshot is distributed under [Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/).

The initial list uses Helsinki Central Station. Device location is requested only after a tap, and ranking happens locally. Directions open an external map with the selected pharmacy as the destination.
