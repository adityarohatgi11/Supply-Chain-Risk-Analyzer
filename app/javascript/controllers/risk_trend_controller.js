import { Controller } from "stimulus"
import Chart from "chart.js/auto"

export default class extends Controller {
  static values = { data: Object }

  connect() {
    if (this.chart) this.chart.destroy()
    const ctx = this.element.getContext('2d')
    const datasets = []
    const colors = ["#007bff", "#28a745", "#ffc107", "#dc3545", "#6f42c1"]
    let colorIndex = 0
    for (const [country, scores] of Object.entries(this.dataValue)) {
      if (scores.length > 0) {
        datasets.push({
          label: country,
          data: scores.map(s => ({ x: s.date, y: s.score })),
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
          y: { title: { display: true, text: 'Risk Score' } }
        }
      }
    })
  }

  disconnect() {
    if (this.chart) this.chart.destroy()
  }
} 