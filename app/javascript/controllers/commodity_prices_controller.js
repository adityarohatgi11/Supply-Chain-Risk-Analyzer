import { Controller } from "stimulus"
import Chart from "chart.js/auto"

export default class extends Controller {
  static values = { data: Object }

  connect() {
    if (this.chart) this.chart.destroy()
    const ctx = this.element.getContext('2d')
    const datasets = []
    const colors = ["#ff9800", "#4caf50", "#2196f3", "#e91e63", "#9c27b0"]
    let colorIndex = 0
    for (const [commodity, prices] of Object.entries(this.dataValue)) {
      if (prices.length > 0) {
        datasets.push({
          label: commodity,
          data: prices.map(p => ({ x: p.date, y: p.price })),
          borderColor: colors[colorIndex % colors.length],
          backgroundColor: colors[colorIndex % colors.length] + '20',
          tension: 0.1
        })
        colorIndex++
      }
    }
    this.chart = new Chart(ctx, {
      type: 'line',
      data: {
        datasets
      },
      options: {
        parsing: false,
        plugins: {
          legend: { display: true },
          tooltip: { enabled: true }
        },
        scales: {
          x: { type: 'time', time: { unit: 'day' }, title: { display: true, text: 'Date' } },
          y: { title: { display: true, text: 'Price' } }
        }
      }
    })
  }

  disconnect() {
    if (this.chart) this.chart.destroy()
  }
} 