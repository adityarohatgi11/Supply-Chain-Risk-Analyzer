import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    // Initialize Leaflet map
    this.map = L.map(this.element).setView([20, 0], 2)
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '&copy; OpenStreetMap contributors'
    }).addTo(this.map)

    // TODO: Fetch country risk data and color countries
    // Example: L.geoJSON(worldGeoJson, { style: ... }).addTo(this.map)
  }
}
